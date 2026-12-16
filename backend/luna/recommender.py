"""
Recomendador de Luna: simple y explicable, sin IA para elegir.

Puntaje = coincide con la necesidad + coincide con tus gustos (recuerdos
"like") + efectividad personal (% de veces que te sentiste mejor después)
+ un poco de novedad − lo mostrado/hecho hace poco − lo que pediste no ver.

El "porqué" se arma con plantillas a partir de esos mismos datos, así nunca
inventa nada y es instantáneo.
"""

import re
from collections import defaultdict
from datetime import timedelta

from django.utils import timezone

from .memory import local_today
from .models import ActivityFeedback, ContentItem, Memory, MemoryKind

NEED_LABELS = {
    "calm": "calmarte", "laugh": "reírte", "distract": "distraerte",
    "sleep": "dormir", "focus": "concentrarte", "energy": "soltar energía",
}


def effectiveness(user):
    """{activity_slug: (helped_count, total_with_before_after)}"""
    stats = defaultdict(lambda: [0, 0])
    for fb in ActivityFeedback.objects.filter(user=user, mood_before__isnull=False, mood_after__isnull=False):
        stats[fb.activity][1] += 1
        if fb.mood_after > fb.mood_before:
            stats[fb.activity][0] += 1
    return {k: tuple(v) for k, v in stats.items()}


def _likes(user):
    words = set()
    texts = []
    for m in Memory.objects.filter(user=user, kind__in=[MemoryKind.LIKE, MemoryKind.HABIT], confirmed=True):
        texts.append(m.text)
        words |= {w.lower() for w in re.findall(r"[a-záéíóúñü-]{3,}", m.text, re.IGNORECASE)}
    return words, texts


def _upcoming_event(user, today):
    return (
        Memory.objects.filter(
            user=user, kind=MemoryKind.EVENT, confirmed=True,
            event_date__gte=today, event_date__lte=today + timedelta(days=2),
        ).order_by("event_date").first()
    )


def recommend(user, need=None, limit=3, now=None):
    now = now or timezone.now()
    today = local_today(getattr(user, "luna_profile", None))
    hidden = set(
        ActivityFeedback.objects.filter(user=user, hide=True).values_list("activity", flat=True)
    )
    recent = set(
        ActivityFeedback.objects.filter(user=user, created_at__gte=now - timedelta(hours=12))
        .values_list("activity", flat=True)
    )
    eff = effectiveness(user)
    like_words, like_texts = _likes(user)
    event = _upcoming_event(user, today)

    results = []
    for item in ContentItem.objects.filter(is_active=True):
        if item.slug in hidden:
            continue
        score = 0.0
        reasons = []
        if need:
            if need not in item.needs:
                continue
            score += 5
        helped, total = eff.get(item.slug, (0, 0))
        if total:
            rate = helped / total
            score += 4 * rate
            if rate >= 0.6:
                reasons.append(f"te ayudó {helped} de {total} veces")
        else:
            score += 0.8  # novedad: algo que aún no probaste
        tag_hits = [t for t in item.tags if t.lower() in like_words]
        if tag_hits:
            score += 3
            reasons.append(f"te gusta lo {tag_hits[0]}" if len(tag_hits[0]) < 12 else "va con tus gustos")
        if item.slug in recent:
            score -= 3
        if event and ("calm" in item.needs or "sleep" in item.needs or "focus" in item.needs):
            score += 1.5
            if not reasons:
                reasons.append(f"tienes cerca: {event.text.lower()}")
        results.append((score, item, reasons))

    results.sort(key=lambda r: r[0], reverse=True)
    out = []
    for score, item, reasons in results[:limit]:
        why = reasons[0] if reasons else (
            f"para {NEED_LABELS.get(need, 'este momento')}" if need else "para probar algo nuevo"
        )
        out.append({"item": item, "why": why[0].upper() + why[1:], "score": round(score, 2)})
    return out


def what_works(user):
    """Lista ordenada para las barras de 'Lo que te funciona'."""
    titles = dict(ContentItem.objects.values_list("slug", "title"))
    rows = []
    for activity, (helped, total) in effectiveness(user).items():
        if total >= 1:
            rows.append({
                "activity": activity,
                "title": titles.get(activity, activity.replace("_", " ").capitalize()),
                "helped": helped,
                "total": total,
                "rate": round(helped / total, 2),
            })
    rows.sort(key=lambda r: (r["rate"], r["total"]), reverse=True)
    return rows
