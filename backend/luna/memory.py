"""
Memoria de Luna.

- extract_memories(): después de cada mensaje, la IA lee los últimos turnos y
  devuelve recuerdos estructurados en JSON (evento, gusto, persona,
  preocupación, hábito, dato). Se validan, se deduplican y los eventos con
  fecha generan un seguimiento para el día siguiente.
- build_memory_context(): elige los recuerdos más útiles para el mensaje
  actual y los formatea para el prompt de Luna.

La IA solo propone; el formato se valida aquí y lo inválido se descarta.
"""

import json
import logging
import re
import threading
from datetime import date, datetime, timedelta
from zoneinfo import ZoneInfo

from django.conf import settings
from django.db import connections
from django.utils import timezone

from .models import FollowUp, FollowUpStatus, LunaProfile, Memory, MemoryKind, MemorySource

logger = logging.getLogger(__name__)

MAX_MEMORIES_IN_PROMPT = 12
MAX_NEW_PER_TURN = 5
WEEKDAYS_ES = ["lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo"]
_VALID_KINDS = {k.value for k in MemoryKind}


def get_profile(user):
    profile, _ = LunaProfile.objects.get_or_create(user=user)
    return profile


def local_today(profile=None):
    tz = ZoneInfo(profile.timezone if profile else "America/Lima")
    return timezone.now().astimezone(tz).date()


# ── Contexto para el chat ────────────────────────────────────────────────────
def _relative_day(d, today):
    delta = (d - today).days
    if delta == 0:
        return "es hoy"
    if delta == 1:
        return "es mañana"
    if delta == -1:
        return "fue ayer"
    if 1 < delta <= 6:
        return f"es el {WEEKDAYS_ES[d.weekday()]}"
    if -6 <= delta < -1:
        return f"fue hace {-delta} días"
    return f"el {d.strftime('%d/%m')}"


_WORD = re.compile(r"[a-záéíóúñü]{4,}", re.IGNORECASE)


def select_memories(user, message="", today=None, limit=MAX_MEMORIES_IN_PROMPT):
    """Ranking simple y explicable: eventos cercanos > importancia > palabras en
    común con el mensaje > recientes."""
    today = today or local_today(getattr(user, "luna_profile", None))
    words = {w.lower() for w in _WORD.findall(message or "")}
    scored = []
    for m in Memory.objects.filter(user=user, confirmed=True):
        score = m.importance
        if m.event_date:
            delta = (m.event_date - today).days
            if -2 <= delta <= 7:
                score += 6
            elif delta < -14:
                score -= 3
        if words and words & {w.lower() for w in _WORD.findall(m.text)}:
            score += 4
        age_days = (timezone.now() - m.updated_at).days
        score += max(0, 2 - age_days / 15)
        scored.append((score, m))
    scored.sort(key=lambda x: x[0], reverse=True)
    return [m for _, m in scored[:limit]]


def format_memories(memories, today):
    lines = []
    for m in memories:
        text = m.text
        if m.event_date:
            text = f"{text} ({_relative_day(m.event_date, today)})"
        lines.append(f"- {text}")
    return "\n".join(lines)


def build_memory_context(user, message=""):
    """Devuelve el texto de memoria para el prompt (resumen + recuerdos), o ''."""
    profile = get_profile(user)
    today = local_today(profile)
    memories = select_memories(user, message, today)
    parts = []
    if profile.nickname:
        parts.append(f"Se llama o prefiere que le digas: {profile.nickname}.")
    if user.memory_summary:
        parts.append(user.memory_summary.strip())
    if memories:
        parts.append(
            "Recuerdos concretos (úsalos solo si vienen al caso; si un evento ya pasó, "
            "pregunta cómo le fue):\n" + format_memories(memories, today)
        )
        Memory.objects.filter(id__in=[m.id for m in memories]).update(last_used_at=timezone.now())
    return "\n\n".join(parts)


# ── Extracción ───────────────────────────────────────────────────────────────
EXTRACTION_PROMPT = """
Eres el cuaderno privado de Luna, una compañera que recuerda lo que su amigo le cuenta.
Lee los últimos mensajes y extrae SOLO datos nuevos y útiles sobre la persona, dichos explícitamente por ella.

Hoy es {weekday} {today}.

Recuerdos que ya tienes (no los repitas; si uno cambió, usa "update_id"):
{existing}

Devuelve SOLO un JSON con esta forma:
{{"memories": [{{"kind": "event|like|person|worry|habit|fact",
  "text": "frase corta en segunda persona, máx. 80 caracteres (p. ej. 'Tienes examen de cálculo', 'Te gusta la ciencia ficción', 'Tu perro se llama Toby')",
  "event_date": "YYYY-MM-DD o null (convierte 'el jueves', 'mañana' a fecha real)",
  "importance": 1-5,
  "sensitive": true/false (salud, familia en conflicto, sexualidad, dinero, temas íntimos),
  "followup_question": "solo para eventos: pregunta corta y cálida para el día siguiente, p. ej. '¿Cómo te fue en el examen de cálculo?'",
  "update_id": número o null}}]}}

Reglas:
- Máximo {max_new} recuerdos. Si no hay nada nuevo, devuelve {{"memories": []}}.
- No guardes saludos, estados de ánimo pasajeros ("hoy estoy cansado") ni nada sobre autolesión o crisis.
- No inventes. Si dudas, no lo guardes.
"""


def _existing_for_prompt(user):
    rows = Memory.objects.filter(user=user).order_by("-updated_at")[:40]
    if not rows:
        return "(ninguno)"
    return "\n".join(f"#{m.id} [{m.kind}] {m.text}" for m in rows)


def _parse_date(value):
    if not value or value in ("null", "None"):
        return None
    try:
        return date.fromisoformat(str(value)[:10])
    except ValueError:
        return None


def parse_extraction(raw):
    """Valida la respuesta de la IA. Devuelve una lista de dicts limpios."""
    if not raw:
        return []
    raw = raw.strip()
    if raw.startswith("```"):
        raw = raw.strip("`")
        raw = raw[raw.find("{"):]
    try:
        data = json.loads(raw[raw.find("{"): raw.rfind("}") + 1])
    except (ValueError, TypeError):
        return []
    items = data.get("memories") if isinstance(data, dict) else None
    if not isinstance(items, list):
        return []
    clean = []
    for it in items[:MAX_NEW_PER_TURN]:
        if not isinstance(it, dict):
            continue
        kind = str(it.get("kind", "")).strip().lower()
        text = str(it.get("text", "")).strip()
        if kind not in _VALID_KINDS or not (3 <= len(text) <= 200):
            continue
        try:
            importance = min(5, max(1, int(it.get("importance", 3))))
        except (TypeError, ValueError):
            importance = 3
        update_id = it.get("update_id")
        clean.append({
            "kind": kind,
            "text": text[:200],
            "event_date": _parse_date(it.get("event_date")) if kind == MemoryKind.EVENT else None,
            "importance": importance,
            "sensitive": bool(it.get("sensitive", False)),
            "followup_question": str(it.get("followup_question") or "").strip()[:200],
            "update_id": update_id if isinstance(update_id, int) else None,
        })
    return clean


def _norm(text):
    return re.sub(r"[^a-záéíóúñü0-9 ]", "", text.lower()).strip()


def save_memories(user, items, source=MemorySource.CHAT):
    """Crea o actualiza recuerdos y sus seguimientos. Devuelve los recuerdos tocados."""
    touched = []
    existing = {_norm(m.text): m for m in Memory.objects.filter(user=user)}
    for it in items:
        memory = None
        if it.get("update_id"):
            memory = Memory.objects.filter(user=user, id=it["update_id"]).first()
        if memory is None:
            memory = existing.get(_norm(it["text"]))
        if memory is not None:
            memory.text = it["text"]
            memory.kind = it["kind"]
            memory.importance = max(memory.importance, it["importance"])
            if it.get("event_date"):
                memory.event_date = it["event_date"]
            memory.save()
        else:
            memory = Memory.objects.create(
                user=user,
                kind=it["kind"],
                text=it["text"],
                event_date=it.get("event_date"),
                importance=it["importance"],
                sensitive=it.get("sensitive", False),
                confirmed=not it.get("sensitive", False),
                source=source,
            )
            existing[_norm(memory.text)] = memory
        if memory.kind == MemoryKind.EVENT and memory.event_date:
            _ensure_followup(user, memory, it.get("followup_question"))
        touched.append(memory)
    return touched


def _ensure_followup(user, memory, question=""):
    due = memory.event_date + timedelta(days=1)
    question = question or f"¿Cómo te fue con esto: {memory.text.lower()}?"
    followup = FollowUp.objects.filter(memory=memory, status=FollowUpStatus.PENDING).first()
    if followup:
        followup.due_date = due
        followup.question = question
        followup.save(update_fields=["due_date", "question"])
    else:
        FollowUp.objects.create(user=user, memory=memory, question=question, due_date=due)


def extract_memories(user, turns, preferred_language=None):
    """turns: lista de {"role", "content"}. Llama a la IA y guarda lo extraído."""
    from therapist.ai_model import _call_groq, GROQ_MODEL
    from therapist.crisis_all import contains_any_crisis_language
    from therapist.groq_budget_guard import check_and_reserve_budget_with_retry, estimate_tokens

    profile = get_profile(user)
    if not profile.learning_enabled:
        return []
    turns = [t for t in turns if t.get("content") and not contains_any_crisis_language(t["content"])]
    if not turns:
        return []
    today = local_today(profile)
    system = EXTRACTION_PROMPT.format(
        weekday=WEEKDAYS_ES[today.weekday()],
        today=today.isoformat(),
        existing=_existing_for_prompt(user),
        max_new=MAX_NEW_PER_TURN,
    )
    transcript = "\n".join(f"{t['role']}: {t['content']}" for t in turns[-6:])
    if not check_and_reserve_budget_with_retry(estimate_tokens(system + transcript), 350, max_wait_seconds=4):
        return []
    payload = {
        "model": GROQ_MODEL,
        "temperature": 0.2,
        "max_tokens": 500,
        "reasoning_effort": "low",
        "response_format": {"type": "json_object"},
        "messages": [
            {"role": "system", "content": system},
            {"role": "user", "content": transcript},
        ],
    }
    try:
        raw = _call_groq(payload)
    except Exception as exc:
        logger.warning("Memory extraction failed for user %s: %s", user.id, exc)
        return []
    return save_memories(user, parse_extraction(raw))


def schedule_extraction(user, history, thoughts, ai_reply, preferred_language=None):
    """Fire-and-forget: no retrasa la respuesta del chat. Desactivado en tests."""
    if settings.TESTING or not getattr(settings, "LUNA_MEMORY_EXTRACTION", True):
        return
    turns = list(history or [])[-4:] + [
        {"role": "user", "content": thoughts},
        {"role": "assistant", "content": ai_reply},
    ]

    def run():
        try:
            extract_memories(user, turns, preferred_language)
        except Exception:
            logger.exception("Memory extraction thread failed for user %s", user.id)
        finally:
            connections.close_all()

    threading.Thread(target=run, daemon=True).start()


# ── Onboarding ───────────────────────────────────────────────────────────────
def save_onboarding(user, nickname, stressors, likes, checkin_hour):
    profile = get_profile(user)
    if nickname:
        profile.nickname = nickname[:60]
    if checkin_hour is not None:
        profile.checkin_hour = checkin_hour
    profile.onboarding_done = True
    profile.save()
    items = [
        {"kind": MemoryKind.WORRY, "text": f"Te estresa: {s}"[:200], "importance": 3, "sensitive": False}
        for s in stressors
    ] + [
        {"kind": MemoryKind.LIKE, "text": f"Te gusta: {l}"[:200], "importance": 3, "sensitive": False}
        for l in likes
    ]
    return save_memories(user, items, source=MemorySource.ONBOARDING)
