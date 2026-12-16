"""Historia para dormir escrita por la IA, personalizada con lo que Luna
recuerda (gustos, mascotas). Si la IA no está disponible, se usa una
historia fija para que la función nunca falle en vivo."""

import json
import logging

from .models import Memory, MemoryKind

logger = logging.getLogger(__name__)

FALLBACK = {
    "title": "La luna que tejía estrellas",
    "paragraphs": [
        "Había una vez una gatita lila llamada Luna que vivía en lo alto de una colina, donde el cielo se ve más cerca.",
        "Cada noche, cuando el mundo se ponía tranquilo, Luna subía al tejado con un ovillo de hilo dorado y tejía estrellas pequeñitas para quien no podía dormir.",
        "Esa noche tejió una especialmente para ti. Era suave y tibia, y brillaba despacio, como cuando respiras hondo y sueltas el aire.",
        "La estrella bajó flotando hasta tu ventana y se quedó ahí, cuidándote. Todo lo que pasó hoy ya está hecho. Mañana será otro día.",
        "Luna se acurrucó a tu lado, cerró los ojos y empezó a ronronear bajito. Y tú, poco a poco, también te dejaste llevar por el sueño.",
    ],
}

PROMPT = """
Eres Luna, una gatita lila y tierna que acompaña a una persona. Escribe una historia corta para dormir, en español,
en segunda persona y con tono muy calmado. Debe durar unos 2 minutos leída en voz alta (180-230 palabras),
con frases cortas, imágenes suaves y un final que invite a dormir. Nada de suspenso, peligro ni sustos.
{personal}
Devuelve SOLO JSON: {{"title": "...", "paragraphs": ["...", "..."]}} con 4 a 6 párrafos.
"""


def _personal_hint(user):
    likes = list(
        Memory.objects.filter(user=user, confirmed=True, kind__in=[MemoryKind.LIKE, MemoryKind.PERSON])
        .values_list("text", flat=True)[:4]
    )
    if not likes:
        return ""
    return "Puedes incluir con delicadeza alguno de estos detalles de la persona: " + "; ".join(likes) + "."


def generate_story(user):
    from therapist.ai_model import GROQ_MODEL, _call_groq
    from therapist.groq_budget_guard import check_and_reserve_budget_with_retry

    if not check_and_reserve_budget_with_retry(400, 500, max_wait_seconds=4):
        return FALLBACK
    payload = {
        "model": GROQ_MODEL,
        "temperature": 0.9,
        "max_tokens": 700,
        "reasoning_effort": "low",
        "response_format": {"type": "json_object"},
        "messages": [{"role": "system", "content": PROMPT.format(personal=_personal_hint(user))},
                     {"role": "user", "content": "Cuéntame una historia para dormir."}],
    }
    try:
        raw = _call_groq(payload)
        data = json.loads(raw[raw.find("{"): raw.rfind("}") + 1])
        paragraphs = [str(p).strip() for p in data.get("paragraphs", []) if str(p).strip()]
        if 3 <= len(paragraphs) <= 8:
            return {"title": str(data.get("title") or "Una historia para ti")[:80], "paragraphs": paragraphs}
    except Exception as exc:
        logger.warning("Story generation failed for user %s: %s", user.id, exc)
    return FALLBACK
