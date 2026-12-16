"""
La IA de Luna elige y explica las recomendaciones.

- Sin necesidad (Inicio/Actividades): las reglas de recommender.py dan los
  ~8 mejores candidatos y la IA elige cuáles sugerir y escribe un "porqué"
  corto y cálido con lo que Luna sabe (gustos, hábitos, eventos próximos,
  antes/después, 👍/👎, hora local).
- Con necesidad (pantalla de calmarte, reírte…): las actividades y su orden
  son fijos (mockup); la IA solo escribe el "porqué" de cada una.
- Dosis de risa: la IA elige 3 categorías de humor del catálogo fijo (HUMOR)
  según gustos y 👍/👎 por categoría, y puede proponer el título. Las URLs
  las arma siempre el backend; con YOUTUBE_API_KEY cada paso lleva un video
  real (youtube.py) con su título, miniatura y canal.

La IA solo propone: se valida el JSON y lo inválido se descarta. Si la IA
falla, tarda, no hay presupuesto o está apagada, se usa el resultado de las
reglas (y la dosis fija). El resultado se cachea por usuario; la clave
incluye una "huella" del feedback y los recuerdos, así un 👍/👎 o un recuerdo
nuevo invalida la caché solo.
"""

import hashlib
import json
import logging
import threading
from collections import defaultdict
from datetime import timedelta
from zoneinfo import ZoneInfo

from django.conf import settings
from django.core.cache import cache
from django.db import connections
from django.db.models import Count, Max
from django.utils import timezone

from .catalog import HUMOR, HUMOR_BY_KEY, dose_step
from .memory import WEEKDAYS_ES, local_today
from .models import ActivityFeedback, ContentItem, Memory, MemoryKind
from .recommender import NEED_LABELS, effectiveness, recommend
from .youtube import with_videos

logger = logging.getLogger(__name__)

DOSE_SLUG = "dosis-risa"
CANDIDATES = 8
CACHE_SECONDS = 25 * 60
AI_WAIT_SECONDS = 6        # lo máximo que la pantalla espera a la IA
BUDGET_WAIT_SECONDS = 1
WHY_MAX = 90               # se pide máx. 70; se tolera un poco más
TITLE_MAX = 70


def ai_enabled():
    return getattr(settings, "LUNA_AI_RECOMMENDATIONS", not settings.TESTING)


# ── Datos de la persona ──────────────────────────────────────────────────────
def _profile(user):
    return getattr(user, "luna_profile", None)


def _fingerprint(user):
    fb = ActivityFeedback.objects.filter(user=user).aggregate(n=Count("id"), last=Max("id"))
    mem = Memory.objects.filter(user=user).aggregate(n=Count("id"), last=Max("updated_at"))
    raw = f"{fb['n']}:{fb['last']}:{mem['n']}:{mem['last']}:{local_today(_profile(user))}"
    return hashlib.sha1(raw.encode()).hexdigest()[:12]


def humor_stats(user):
    """{categoria: [👍, 👎]} de la dosis de risa."""
    stats = defaultdict(lambda: [0, 0])
    rows = ActivityFeedback.objects.filter(user=user, activity=DOSE_SLUG, liked__isnull=False).exclude(variant="")
    for variant, liked in rows.values_list("variant", "liked"):
        if variant in HUMOR_BY_KEY:
            stats[variant][0 if liked else 1] += 1
    return dict(stats)


def _local_now(user):
    profile = _profile(user)
    return timezone.now().astimezone(ZoneInfo(profile.timezone if profile else "America/Lima"))


def _context(user, candidates, with_dose):
    now = _local_now(user)
    today = now.date()
    lines = [f"Hora local: {WEEKDAYS_ES[now.weekday()]} {now:%H:%M}."]

    likes = list(
        Memory.objects.filter(user=user, confirmed=True, kind__in=[MemoryKind.LIKE, MemoryKind.HABIT])
        .order_by("-importance", "-updated_at").values_list("text", flat=True)[:10]
    )
    lines.append("Gustos y hábitos:\n" + ("\n".join(f"- {t}" for t in likes) if likes else "- (no sabemos aún)"))

    events = Memory.objects.filter(
        user=user, kind=MemoryKind.EVENT, confirmed=True,
        event_date__gte=today, event_date__lte=today + timedelta(days=3),
    ).order_by("event_date")[:3]
    if events:
        lines.append("Eventos próximos:\n" + "\n".join(
            f"- {e.text} ({'hoy' if e.event_date == today else 'mañana' if (e.event_date - today).days == 1 else WEEKDAYS_ES[e.event_date.weekday()]})"
            for e in events
        ))

    titles = dict(ContentItem.objects.values_list("slug", "title"))
    eff = effectiveness(user)
    liked = defaultdict(lambda: [0, 0])
    for activity, value in ActivityFeedback.objects.filter(user=user, liked__isnull=False).values_list("activity", "liked"):
        liked[activity][0 if value else 1] += 1
    history = []
    for slug in sorted(set(eff) | set(liked)):
        parts = []
        if slug in eff:
            helped, total = eff[slug]
            parts.append(f"se sintió mejor después {helped} de {total} veces")
        if slug in liked:
            up, down = liked[slug]
            parts.append(f"{up} me gusta, {down} no me gusta")
        history.append(f"- {titles.get(slug, slug)}: " + "; ".join(parts))
    if history:
        lines.append("Cómo le fue con actividades:\n" + "\n".join(history[:12]))

    recent = set(
        ActivityFeedback.objects.filter(user=user, created_at__gte=timezone.now() - timedelta(hours=12))
        .values_list("activity", flat=True)
    )
    if recent:
        lines.append("Ya hizo hace poco: " + ", ".join(titles.get(s, s) for s in sorted(recent)) + ".")

    lines.append("Actividades candidatas (usa SOLO estos slugs):\n" + "\n".join(
        f"- {r['item'].slug}: {r['item'].title} — {r['item'].subtitle} | para "
        f"{', '.join(NEED_LABELS.get(n, n) for n in r['item'].needs)} | {', '.join(r['item'].tags)} | "
        f"{r['item'].duration_min} min | dato: {r['why']}"
        for r in candidates
    ))

    if with_dose:
        stats = humor_stats(user)
        lines.append("Categorías de humor (usa SOLO estas claves):\n" + "\n".join(
            f"- {key}: {label}" + (f" (👍 {stats[key][0]}, 👎 {stats[key][1]})" if key in stats else "")
            for key, label, *_ in HUMOR
        ))
    return "\n\n".join(lines)


PROMPT = """
Eres Luna, una gatita lila y cálida que acompaña a una persona joven. Hablas en español, de tú.
Te paso lo que sabes de la persona y las actividades disponibles. No inventes nada que no esté en estos datos.

{context}

Tarea:
{task}
Reglas para cada "why": una frase en segunda persona, cálida, máximo 70 caracteres, basada solo en los datos
(un gusto, algo que le ayudó, un evento próximo o la hora). Si no hay un dato personal útil, una razón simple.
No digas que algo le ayuda o le gusta si no aparece en los datos. No cites la hora exacta.
Sin diagnósticos, sin promesas, sin comillas.

Devuelve SOLO JSON con esta forma:
{shape}
"""

TASK_PICK = ("Elige exactamente {limit} actividades distintas de las candidatas: las que mejor le vengan ahora "
             "según sus gustos, lo que le funcionó y la hora. Evita las que no le gustaron o que hizo hace poco.")
TASK_WHY = ("Estas actividades ya están elegidas y en orden; no cambies cuáles ni el orden. "
            "Escribe el porqué de CADA una (para {need}).")
TASK_DOSE = ("\nAdemás, elige 3 categorías de humor distintas para su 'Dosis de risa': más de lo que le gustó (👍) "
             "y de sus gustos; evita las que tienen más 👎 que 👍. Para cada una propone un título corto y divertido "
             "(máx. 60 caracteres) de un video típico de esa categoría.")


def _build_payload(context, task, with_dose):
    shape = '{"picks": [{"slug": "...", "why": "..."}]' + (
        ', "dose": [{"category": "...", "title": "..."}]}' if with_dose else "}"
    )
    from therapist.ai_model import GROQ_MODEL

    return {
        "model": GROQ_MODEL,
        "temperature": 0.5,
        "max_tokens": 450,
        "reasoning_effort": "low",
        "response_format": {"type": "json_object"},
        "messages": [
            {"role": "system", "content": PROMPT.format(context=context, task=task + (TASK_DOSE if with_dose else ""), shape=shape)},
            {"role": "user", "content": "¿Qué me sugieres ahora?"},
        ],
    }


# ── Validación ───────────────────────────────────────────────────────────────
def _clean_text(value, max_len):
    text = " ".join(str(value or "").split()).strip("\"'“”«» ")
    if not (3 <= len(text) <= max_len):
        return ""
    return text[0].upper() + text[1:]


def parse_ai(raw, allowed_slugs, with_dose):
    """Devuelve {"picks": [{"slug","why"}], "dose": [{"category","title"}] | None} o None."""
    try:
        data = json.loads(raw[raw.find("{"): raw.rfind("}") + 1])
    except (ValueError, TypeError, AttributeError):
        return None
    if not isinstance(data, dict):
        return None
    picks, seen = [], set()
    for p in data.get("picks") or []:
        if not isinstance(p, dict):
            continue
        slug = str(p.get("slug", "")).strip()
        if slug in allowed_slugs and slug not in seen:
            seen.add(slug)
            picks.append({"slug": slug, "why": _clean_text(p.get("why"), WHY_MAX)})
    dose = None
    if with_dose and isinstance(data.get("dose"), list):
        dose, used = [], set()
        for d in data["dose"]:
            if not isinstance(d, dict):
                continue
            key = str(d.get("category", "")).strip().lower()
            if key in HUMOR_BY_KEY and key not in used:
                used.add(key)
                dose.append({"category": key, "title": _clean_text(d.get("title"), TITLE_MAX)})
        dose = dose[:3] or None
    if not picks and not dose:
        return None
    return {"picks": picks, "dose": dose}


# ── Llamada con espera corta ─────────────────────────────────────────────────
def _ask_ai(payload, allowed_slugs, with_dose, on_late):
    """Llama a la IA en un hilo y espera como mucho AI_WAIT_SECONDS. Devuelve
    (resultado o None, llegó_tarde). Si llega tarde, `on_late(result)` la
    guarda en caché para la próxima carga."""
    from therapist.ai_model import _call_groq
    from therapist.groq_budget_guard import check_and_reserve_budget_with_retry, estimate_tokens

    prompt = payload["messages"][0]["content"]
    if not check_and_reserve_budget_with_retry(estimate_tokens(prompt), payload["max_tokens"],
                                               max_wait_seconds=BUDGET_WAIT_SECONDS):
        return None, False

    box = {"raw": None, "gave_up": False}
    lock = threading.Lock()
    done = threading.Event()

    def run():
        try:
            box["raw"] = _call_groq(payload)
        except Exception as exc:
            logger.warning("AI recommendations failed: %s", exc)
        with lock:
            late = box["gave_up"]
            done.set()
        if late and box["raw"]:
            try:
                result = parse_ai(box["raw"], allowed_slugs, with_dose)
                if result:
                    on_late(result)
            except Exception:
                logger.exception("AI recommendations late save failed")
            finally:
                connections.close_all()

    threading.Thread(target=run, daemon=True).start()
    done.wait(AI_WAIT_SECONDS)
    with lock:
        if not done.is_set():
            box["gave_up"] = True
            return None, True
    return (parse_ai(box["raw"], allowed_slugs, with_dose) if box["raw"] else None), False


# ── Dosis de risa ────────────────────────────────────────────────────────────
def _with_categories(steps):
    """Pasos del admin/catálogo con la categoría puesta (la app la manda con 👍/👎)."""
    by_subtitle = {h[1].lower(): h[0] for h in HUMOR}
    out = []
    for s in steps or []:
        s = dict(s)
        if not s.get("category"):
            key = by_subtitle.get(str(s.get("subtitle", "")).lower())
            if key:
                s["category"] = key
        out.append(s)
    return out


def _dose_steps(user, picks):
    """3 pasos a partir de lo que eligió la IA; completa con lo que más le gustó."""
    stats = humor_stats(user)
    steps = [dose_step(p["category"], p.get("title", "")) for p in picks[:3]]
    if len(steps) < 3:
        used = {s["category"] for s in steps}
        # Lo que más 👍 neto tiene primero; lo de 👎 neto queda al final.
        ranked = sorted(
            (k for k, *_ in HUMOR if k not in used),
            key=lambda k: stats.get(k, [0, 0])[0] - stats.get(k, [0, 0])[1], reverse=True,
        )
        steps += [dose_step(k) for k in ranked[: 3 - len(steps)]]
    return steps


def cached_dose_steps(user, item):
    """Para /content/: la dosis personalizada si ya está en caché; si no, la fija."""
    if ai_enabled():
        picks = cache.get(f"luna:ai:dose:{user.id}:{_fingerprint(user)}")
        if picks:
            return with_videos(user, _dose_steps(user, picks))
    return with_videos(user, _with_categories(item.steps))


# ── Punto de entrada ─────────────────────────────────────────────────────────
def personalize(user, need=None, limit=3):
    """Lista de {"item", "why", "steps"} lista para la vista. Nunca falla ni
    devuelve vacío si las reglas tienen algo."""
    if need:
        base = recommend(user, need=need, limit=limit)
        base.sort(key=lambda r: r["item"].position)  # mismo orden que el mockup
        candidates = base
    else:
        candidates = recommend(user, limit=max(CANDIDATES, limit))
        base = candidates[:limit]

    picks, dose = None, None
    if candidates and ai_enabled():
        try:
            picks, dose = _ai_choices(user, need, limit, candidates)
        except Exception:
            logger.exception("AI recommendations failed for user %s", user.id)
            picks, dose = None, None

    by_slug = {r["item"].slug: r for r in candidates}
    if picks and not need:
        chosen = [by_slug[p["slug"]] for p in picks if p["slug"] in by_slug][:limit]
        chosen += [r for r in candidates if r not in chosen][: limit - len(chosen)]
    else:
        chosen = base
    whys = {p["slug"]: p["why"] for p in (picks or []) if p.get("why")}

    out = []
    for r in chosen:
        item = r["item"]
        steps = item.steps
        if item.slug == DOSE_SLUG:
            steps = with_videos(user, _dose_steps(user, dose) if dose else _with_categories(item.steps))
        out.append({"item": item, "why": whys.get(item.slug, r["why"]), "steps": steps})
    return out


def _ai_choices(user, need, limit, candidates):
    fp = _fingerprint(user)
    picks_key = f"luna:ai:recs:{user.id}:{need or 'all'}:{limit}:{fp}"
    dose_key = f"luna:ai:dose:{user.id}:{fp}"
    picks = cache.get(picks_key)
    dose = cache.get(dose_key)
    with_dose = dose is None and any(r["item"].slug == DOSE_SLUG for r in candidates)
    if picks is not None and not with_dose:
        return picks, dose

    inflight = f"luna:ai:inflight:{user.id}:{need or 'all'}:{limit}"
    if not cache.add(inflight, 1, AI_WAIT_SECONDS * 6):
        return picks, dose  # ya hay una llamada en curso: reglas por ahora

    def save(result):
        if result["picks"] and picks is None:
            cache.set(picks_key, result["picks"], CACHE_SECONDS)
        if with_dose:  # [] = la IA no eligió dosis: se usa la fija sin volver a preguntar
            cache.set(dose_key, result["dose"] or [], CACHE_SECONDS)
        cache.delete(inflight)

    task = TASK_WHY.format(need=NEED_LABELS.get(need, need)) if need else TASK_PICK.format(limit=min(limit, len(candidates)))
    payload = _build_payload(_context(user, candidates, with_dose), task, with_dose)
    allowed = {r["item"].slug for r in candidates}
    result, late = _ask_ai(payload, allowed, with_dose, on_late=save)
    if result is None:
        if not late:
            cache.delete(inflight)  # si llega tarde, lo libera el hilo
        return picks, dose
    save(result)
    return (picks if picks is not None else result["picks"]), (result["dose"] or dose)
