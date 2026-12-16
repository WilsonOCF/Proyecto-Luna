"""
crisis_es.py

Spanish-language sibling of therapist/crisis.py (English) and
therapist/crisis_ar.py (Arabic). Same philosophy: broad, plain substring
matching, tolerant of false positives — a missed crisis message is worse
than a false alarm. No NLP, nothing clever, so the list stays auditable.

Both the input and the keywords go through normalize_es(): lowercase,
accents stripped (á -> a, ñ is kept), curly apostrophes and repeated
whitespace collapsed. So "no quiero vivir" also matches "No QUIERO vivír".

Phrases that are alarming only in context ("me muero de risa", "me mata
el calor") are deliberately NOT listed, and a narrow safe-phrase list
removes a few common idioms before matching.
"""

import re
import unicodedata

CRISIS_KEYWORDS_ES = [
    # Direct statements
    "quiero morir", "quiero morirme", "me quiero morir", "deseo morir",
    "no quiero vivir", "no quiero seguir viviendo", "no quiero estar aqui",
    "no quiero existir", "ya no quiero existir", "quisiera no existir",
    "quiero desaparecer para siempre", "desaparecer para siempre",
    "quitarme la vida", "me quiero quitar la vida", "acabar con mi vida",
    "terminar con mi vida", "poner fin a mi vida",
    "suicidarme", "suicidio", "suicida", "me voy a suicidar", "pienso en suicidarme",
    "matarme", "me voy a matar", "me quiero matar",
    # Self-harm
    "hacerme daño", "hacerme dano", "lastimarme", "cortarme", "me corto", "autolesion", "autolesionarme",
    # Hopelessness / intent
    "no tiene sentido vivir", "no vale la pena vivir", "mi vida no vale nada",
    "estarian mejor sin mi", "todos estarian mejor sin mi", "seria mejor estar muerto",
    "seria mejor estar muerta", "mejor muerto", "mejor muerta",
    "no aguanto mas vivir", "ya no puedo mas con la vida",
    # Plan / farewell
    "tengo un plan para morir", "esta es mi despedida", "me despido de todos",
    "tome muchas pastillas", "me tome todas las pastillas",
]

_SAFE_PHRASES_ES = re.compile(
    r"\bno\s+(?:me\s+)?quiero\s+morir\b|\bescuadron\s+suicida\b",
    re.IGNORECASE,
)


def normalize_es(text: str) -> str:
    text = text.replace("’", "'").replace("‘", "'").lower()
    # Strip accents but keep ñ (n + combining tilde would otherwise become n).
    text = text.replace("ñ", "\0")
    text = "".join(
        c for c in unicodedata.normalize("NFD", text) if unicodedata.category(c) != "Mn"
    )
    text = text.replace("\0", "ñ")
    return " ".join(text.split())


_PATTERN_ES = re.compile("|".join(re.escape(normalize_es(k)) for k in CRISIS_KEYWORDS_ES))


def contains_crisis_language_es(text: str) -> bool:
    if not text:
        return False
    normalized = _SAFE_PHRASES_ES.sub(" ", normalize_es(text))
    return bool(_PATTERN_ES.search(normalized))
