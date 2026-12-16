"""
Videos reales de YouTube para la "Dosis de risa" (YouTube Data API v3).

Por cada categoría de humor (HUMOR en catalog.py) se busca una vez al día
con search.list (cuesta 100 unidades de 10.000/día) y se guardan los
resultados en el caché de Django. Cada paso de la dosis recibe un video de
esa lista: enlace directo, título real, miniatura y canal. El video rota por
día y con cada 👍/👎 de esa categoría, así no se repite en dosis seguidas.

Nunca se inventan ids: solo se usan los que devuelve la API. Si no hay
YOUTUBE_API_KEY, la API falla o no hay resultados, el paso queda como
estaba (la búsqueda de YouTube de siempre).
"""

import hashlib
import html
import logging
import re
from concurrent.futures import ThreadPoolExecutor

import requests
from django.conf import settings
from django.core.cache import cache
from django.utils import timezone

from .catalog import HUMOR_BY_KEY, YT

logger = logging.getLogger(__name__)

SEARCH_URL = "https://www.googleapis.com/youtube/v3/search"
WATCH = "https://www.youtube.com/watch?v="
CACHE_SECONDS = 24 * 60 * 60
FAIL_SECONDS = 15 * 60          # tras un error no se reintenta enseguida
TIMEOUT = (3, 4)                # conexión, lectura
MAX_RESULTS = 10
VIDEO_ID = re.compile(r"^[A-Za-z0-9_-]{11}$")


def api_key():
    return getattr(settings, "YOUTUBE_API_KEY", "") or ""


def _cache_key(query):
    return "luna:yt:v1:" + hashlib.sha1(query.encode()).hexdigest()[:16]


def _clean(value):
    return " ".join(html.unescape(str(value or "")).split())


def parse_search(data):
    """Videos de una respuesta de search.list: [{id, title, thumbnail, channel}]."""
    videos, seen = [], set()
    for entry in (data or {}).get("items") or []:
        if not isinstance(entry, dict):
            continue
        ident = entry.get("id") or {}
        vid = ident.get("videoId") if isinstance(ident, dict) else None
        if ident.get("kind", "youtube#video") != "youtube#video" or not isinstance(vid, str):
            continue
        if not VIDEO_ID.match(vid) or vid in seen:
            continue
        snippet = entry.get("snippet") or {}
        if snippet.get("liveBroadcastContent", "none") != "none":
            continue  # en vivo o programado: no es un video corto
        title = _clean(snippet.get("title"))
        if not title:
            continue
        thumbs = snippet.get("thumbnails") or {}
        thumb = next((thumbs[q]["url"] for q in ("high", "medium", "default")
                      if isinstance(thumbs.get(q), dict) and thumbs[q].get("url")), "")
        seen.add(vid)
        videos.append({"id": vid, "title": title, "thumbnail": thumb,
                       "channel": _clean(snippet.get("channelTitle"))})
    return videos


def _fetch(query, key):
    """Llama a la API. Devuelve la lista de videos o None si falló."""
    params = {
        "part": "snippet", "type": "video", "q": query, "maxResults": MAX_RESULTS,
        "safeSearch": "strict", "relevanceLanguage": "es", "regionCode": "PE",
        "videoEmbeddable": "true", "key": key,
    }
    videos = []
    try:
        # Cortos (<4 min) y, si no alcanzan, medianos (4-20 min).
        for duration in ("short", "medium"):
            r = requests.get(SEARCH_URL, params={**params, "videoDuration": duration}, timeout=TIMEOUT)
            r.raise_for_status()
            known = {v["id"] for v in videos}
            videos += [v for v in parse_search(r.json()) if v["id"] not in known]
            if len(videos) >= 5:
                break
    except (requests.RequestException, ValueError) as exc:
        # No se registra la URL: lleva la clave.
        logger.warning("YouTube search failed (%s)", type(exc).__name__)
        return videos or None
    return videos


def videos_for(queries):
    """{query: [videos]} usando el caché; busca en paralelo lo que falta."""
    key = api_key()
    if not key or not queries:
        return {}
    out, missing = {}, []
    for q in queries:
        cached = cache.get(_cache_key(q))
        if cached is None:
            missing.append(q)
        else:
            out[q] = cached
    if missing:
        with ThreadPoolExecutor(max_workers=min(3, len(missing))) as pool:
            fetched = list(pool.map(lambda q: _fetch(q, key), missing))
        for q, videos in zip(missing, fetched):
            # [] también se guarda (un rato) para no gastar cuota en cada carga.
            cache.set(_cache_key(q), videos or [], CACHE_SECONDS if videos else FAIL_SECONDS)
            out[q] = videos or []
    return out


def _rotation(user, category):
    """Cambia cada día y con cada 👍/👎 de la categoría: no repite en dosis seguidas."""
    from .ai_picks import DOSE_SLUG
    from .models import ActivityFeedback

    rated = ActivityFeedback.objects.filter(user=user, activity=DOSE_SLUG, variant=category).count()
    return timezone.localdate().toordinal() + rated + (user.id or 0)


def _is_search(url):
    return not url or str(url).startswith(YT)


def with_videos(user, steps):
    """Pone un video real en cada paso de la dosis que tenga categoría y una
    búsqueda como url. Nunca falla: ante cualquier problema devuelve los pasos
    tal cual."""
    steps = [dict(s) for s in steps or []]
    if not api_key():
        return steps
    try:
        wanted = [s for s in steps if s.get("category") in HUMOR_BY_KEY and _is_search(s.get("url"))]
        found = videos_for(sorted({HUMOR_BY_KEY[s["category"]][4] for s in wanted}))
        used = set()
        for s in wanted:
            videos = [v for v in found.get(HUMOR_BY_KEY[s["category"]][4], []) if v["id"] not in used]
            if not videos:
                continue
            v = videos[_rotation(user, s["category"]) % len(videos)]
            used.add(v["id"])
            s.update(url=WATCH + v["id"], text=v["title"], thumbnail=v["thumbnail"], channel=v["channel"])
    except Exception:
        logger.exception("YouTube videos failed")
        return steps
    return steps
