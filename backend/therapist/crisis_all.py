"""Runs every language's crisis detector (en, ar, es). Use this wherever text
is redacted or screened regardless of the user's preferred language."""

from .crisis import contains_crisis_language
from .crisis_ar import contains_crisis_language_ar
from .crisis_es import contains_crisis_language_es


def contains_any_crisis_language(text: str) -> bool:
    return (
        contains_crisis_language(text)
        or contains_crisis_language_ar(text)
        or contains_crisis_language_es(text)
    )
