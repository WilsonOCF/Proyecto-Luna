"""Videos reales de la dosis de risa con la YouTube Data API simulada."""

from unittest.mock import MagicMock, patch

import requests
from django.core.cache import cache
from django.core.management import call_command
from django.test import TestCase, override_settings
from rest_framework.test import APIClient

from accounts.models import User

from . import youtube
from .catalog import HUMOR_BY_KEY, YT, dose_step
from .models import ActivityFeedback

GET = "luna.youtube.requests.get"
URL = "/api/v1/luna/recommendations/"


def item(vid, title="Un video", channel="Canal", kind="youtube#video", live="none", thumbs=True):
    snippet = {"title": title, "channelTitle": channel, "liveBroadcastContent": live}
    if thumbs:
        snippet["thumbnails"] = {
            "default": {"url": f"https://i.ytimg.com/vi/{vid}/default.jpg"},
            "medium": {"url": f"https://i.ytimg.com/vi/{vid}/mqdefault.jpg"},
            "high": {"url": f"https://i.ytimg.com/vi/{vid}/hqdefault.jpg"},
        }
    return {"id": {"kind": kind, "videoId": vid}, "snippet": snippet}


def response(*items, status=200):
    r = MagicMock()
    r.json.return_value = {"items": list(items)}
    r.status_code = status
    if status >= 400:
        r.raise_for_status.side_effect = requests.HTTPError(f"{status}")
    return r


def ids(n, prefix="vid"):
    return [f"{prefix}{i:0{11 - len(prefix)}d}" for i in range(n)]


@override_settings(YOUTUBE_API_KEY="test-key")
class YoutubeTests(TestCase):
    def setUp(self):
        cache.clear()
        self.user = User.objects.create(email="yt@example.com", username="yt")

    def test_parse_keeps_only_real_videos_and_decodes_titles(self):
        data = {"items": [
            item("abcdefghijk", title="Perritos &amp; gatos: &#39;¡no!&#39;", channel="Risas &quot;TV&quot;"),
            item("abcdefghijk"),                                   # repetido
            {"id": {"kind": "youtube#channel", "channelId": "UCxyz"}, "snippet": {"title": "Canal"}},
            item("live0000000", live="live"),                      # en vivo
            item("bad id"),                                        # id con forma rara
            item("notitle0000", title="  "),
            item("nothumb0000", thumbs=False),
            "basura",
        ]}
        videos = youtube.parse_search(data)
        self.assertEqual([v["id"] for v in videos], ["abcdefghijk", "nothumb0000"])
        self.assertEqual(videos[0]["title"], "Perritos & gatos: '¡no!'")
        self.assertEqual(videos[0]["channel"], 'Risas "TV"')
        self.assertEqual(videos[0]["thumbnail"], "https://i.ytimg.com/vi/abcdefghijk/hqdefault.jpg")
        self.assertEqual(videos[1]["thumbnail"], "")
        self.assertEqual(youtube.parse_search({}), [])
        self.assertEqual(youtube.parse_search(None), [])

    def test_step_gets_a_real_video_from_the_api(self):
        vids = ids(6)
        with patch(GET, return_value=response(*[item(v, title=f"Video {v} &#39;ja&#39;") for v in vids])) as get:
            [step] = youtube.with_videos(self.user, [dose_step("animales", "Título de la IA")])
        self.assertIn(step["url"].removeprefix(youtube.WATCH), vids)
        self.assertTrue(step["url"].startswith("https://www.youtube.com/watch?v="))
        vid = step["url"].removeprefix(youtube.WATCH)
        self.assertEqual(step["text"], f"Video {vid} 'ja'")
        self.assertEqual(step["thumbnail"], f"https://i.ytimg.com/vi/{vid}/hqdefault.jpg")
        self.assertEqual(step["channel"], "Canal")
        self.assertEqual((step["subtitle"], step["illustration"], step["category"]), ("Animales", "dog", "animales"))
        params = get.call_args.kwargs["params"]
        self.assertEqual(params["q"], HUMOR_BY_KEY["animales"][4])
        self.assertEqual((params["type"], params["safeSearch"], params["relevanceLanguage"], params["regionCode"]),
                         ("video", "strict", "es", "PE"))
        self.assertEqual(params["videoDuration"], "short")
        self.assertEqual(params["key"], "test-key")
        self.assertIsNotNone(get.call_args.kwargs["timeout"])

    def test_results_are_cached_per_category(self):
        with patch(GET, return_value=response(*[item(v) for v in ids(6)])) as get:
            youtube.with_videos(self.user, [dose_step("animales"), dose_step("fails")])
            youtube.with_videos(self.user, [dose_step("animales"), dose_step("fails")])
            youtube.with_videos(self.user, [dose_step("fails")])
        self.assertEqual(get.call_count, 2)  # una búsqueda por categoría
        self.assertEqual({c.kwargs["params"]["q"] for c in get.call_args_list},
                         {HUMOR_BY_KEY["animales"][4], HUMOR_BY_KEY["fails"][4]})

    def test_few_short_results_also_search_medium(self):
        with patch(GET, side_effect=[response(item("short000000")), response(item("medium00000"), item("short000000"))]) as get:
            videos = youtube.videos_for(["q"])["q"]
        self.assertEqual([c.kwargs["params"]["videoDuration"] for c in get.call_args_list], ["short", "medium"])
        self.assertEqual([v["id"] for v in videos], ["short000000", "medium00000"])

    def test_without_key_keeps_the_search_url(self):
        with override_settings(YOUTUBE_API_KEY=""), patch(GET) as get:
            [step] = youtube.with_videos(self.user, [dose_step("animales")])
        get.assert_not_called()
        self.assertEqual(step, dose_step("animales"))
        self.assertTrue(step["url"].startswith(YT))
        self.assertNotIn("thumbnail", step)

    def test_http_error_or_timeout_falls_back_and_is_not_retried_at_once(self):
        for failure in (response(status=403), requests.Timeout("lento"), requests.ConnectionError("sin red")):
            cache.clear()
            kwargs = {"side_effect": failure} if isinstance(failure, Exception) else {"return_value": failure}
            with patch(GET, **kwargs) as get:
                [step] = youtube.with_videos(self.user, [dose_step("standup")])
                youtube.with_videos(self.user, [dose_step("standup")])
            self.assertEqual(step, dose_step("standup"))
            self.assertEqual(get.call_count, 1)  # el fallo se cachea un rato

    def test_bad_json_or_no_results_falls_back(self):
        bad = MagicMock()
        bad.json.side_effect = ValueError("no es json")
        for r in (bad, response()):
            cache.clear()
            with patch(GET, return_value=r):
                [step] = youtube.with_videos(self.user, [dose_step("absurdo")])
            self.assertEqual(step, dose_step("absurdo"))

    def test_never_invents_ids(self):
        vids = ids(3, "real")
        with patch(GET, return_value=response(*[item(v) for v in vids])):
            steps = youtube.with_videos(self.user, [dose_step(k) for k in ("animales", "fails", "bebes")])
        got = [s["url"].removeprefix(youtube.WATCH) for s in steps]
        self.assertTrue(all(g in vids for g in got))
        self.assertEqual(len(set(got)), 3)  # sin repetir dentro de la dosis

    def test_video_rotates_after_rating(self):
        with patch(GET, return_value=response(*[item(v) for v in ids(5)])):
            first = youtube.with_videos(self.user, [dose_step("animales")])[0]["url"]
            ActivityFeedback.objects.create(user=self.user, activity="dosis-risa", variant="animales", liked=True)
            second = youtube.with_videos(self.user, [dose_step("animales")])[0]["url"]
        self.assertNotEqual(first, second)

    def test_custom_admin_url_is_kept(self):
        custom = {**dose_step("animales"), "url": "https://example.com/mi-video"}
        with patch(GET, return_value=response(item("abcdefghijk"))) as get:
            [step] = youtube.with_videos(self.user, [custom])
        get.assert_not_called()
        self.assertEqual(step, custom)

    def test_recommendations_endpoint_returns_real_videos(self):
        call_command("seed_luna_content", verbosity=0)
        c = APIClient()
        c.force_authenticate(self.user)
        with patch(GET, return_value=response(*[item(v, title="Risa &amp; más") for v in ids(6)])):
            data = c.get(URL, {"need": "laugh"}).data
            content = c.get("/api/v1/luna/content/").data
        dose = next(d for d in data if d["slug"] == "dosis-risa")
        self.assertEqual(len(dose["steps"]), 3)
        for s in dose["steps"]:
            self.assertTrue(s["url"].startswith(youtube.WATCH))
            self.assertEqual(s["text"], "Risa & más")
            self.assertTrue({"subtitle", "illustration", "category", "thumbnail", "channel"} <= set(s))
        rows = content if isinstance(content, list) else content.get("results", content)
        dose_row = next(r for r in rows if r["slug"] == "dosis-risa")
        self.assertTrue(all(s["url"].startswith(youtube.WATCH) for s in dose_row["steps"]))
