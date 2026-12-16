"""La IA elige recomendaciones y la dosis de risa (IA simulada)."""

import json
import time
from unittest.mock import patch

from django.core.management import call_command
from django.test import TestCase, override_settings
from rest_framework.test import APIClient

from accounts.models import User

from . import ai_picks
from .models import ActivityFeedback, Memory
from .recommender import recommend

CALL = "therapist.ai_model._call_groq"
BUDGET = "therapist.groq_budget_guard.check_and_reserve_budget_with_retry"
URL = "/api/v1/luna/recommendations/"


def ai(picks=None, dose=None):
    data = {"picks": picks or []}
    if dose is not None:
        data["dose"] = dose
    return json.dumps(data, ensure_ascii=False)


@override_settings(LUNA_AI_RECOMMENDATIONS=True)
@patch(BUDGET, return_value=True)
class AiRecommendationTests(TestCase):
    def setUp(self):
        call_command("seed_luna_content", verbosity=0)
        self.user = User.objects.create(email="ana@example.com", username="ana")
        self.c = APIClient()
        self.c.force_authenticate(self.user)

    def get(self, **params):
        r = self.c.get(URL, params)
        self.assertEqual(r.status_code, 200)
        return r.data

    def rules(self, **params):
        with override_settings(LUNA_AI_RECOMMENDATIONS=False):
            return self.get(**params)

    def test_ai_chooses_among_candidates_with_its_why(self, _b):
        Memory.objects.create(user=self.user, kind="like", text="Te gusta el sudoku")
        candidates = [r["item"].slug for r in recommend(self.user, limit=ai_picks.CANDIDATES)]
        a, b = candidates[-1], candidates[-2]  # las que las reglas pondrían al final
        raw = ai([{"slug": a, "why": "Te encanta esto y despeja la mente"}, {"slug": b, "why": "Un rato distinto"}])
        with patch(CALL, return_value=raw) as call:
            data = self.get(limit=2)
        self.assertEqual([d["slug"] for d in data], [a, b])
        self.assertEqual(data[0]["why"], "Te encanta esto y despeja la mente")
        prompt = call.call_args[0][0]["messages"][0]["content"]
        self.assertIn("Te gusta el sudoku", prompt)
        self.assertIn("Hora local", prompt)
        self.assertEqual(call.call_args[0][0]["response_format"], {"type": "json_object"})

    def test_invalid_slugs_are_dropped_and_filled_with_rules(self, _b):
        valid = [r["item"].slug for r in recommend(self.user, limit=ai_picks.CANDIDATES)][-1]
        raw = ai([{"slug": "inventada", "why": "No existe"}, {"slug": valid, "why": "Para distraerte un rato"},
                  {"slug": valid, "why": "Repetida"}, "basura"])
        with patch(CALL, return_value=raw):
            data = self.get(limit=3)
        slugs = [d["slug"] for d in data]
        self.assertEqual(len(slugs), 3)
        self.assertEqual(slugs[0], valid)
        self.assertNotIn("inventada", slugs)
        self.assertEqual(len(set(slugs)), 3)

    def test_error_falls_back_to_rules(self, _b):
        expected = self.rules(limit=3)
        with patch(CALL, side_effect=RuntimeError("caído")):
            data = self.get(limit=3)
        self.assertEqual([(d["slug"], d["why"]) for d in data], [(d["slug"], d["why"]) for d in expected])

    def test_garbage_and_no_budget_fall_back_to_rules(self, budget):
        expected = [d["slug"] for d in self.rules(limit=2)]
        with patch(CALL, return_value="no es json"):
            self.assertEqual([d["slug"] for d in self.get(limit=2)], expected)
        budget.return_value = False
        with patch(CALL) as call:
            self.assertEqual([d["slug"] for d in self.get(limit=2)], expected)
        call.assert_not_called()

    def test_slow_ai_does_not_block_the_screen(self, _b):
        def slow(_payload):
            time.sleep(0.5)
            return "tarde"  # respuesta inválida: el hilo no guarda nada
        expected = [d["slug"] for d in self.rules(limit=2)]
        with patch.object(ai_picks, "AI_WAIT_SECONDS", 0.05), patch(CALL, side_effect=slow):
            start = time.monotonic()
            data = self.get(limit=2)
            self.assertLess(time.monotonic() - start, 0.45)
        self.assertEqual([d["slug"] for d in data], expected)
        time.sleep(0.6)

    def test_result_is_cached_until_new_feedback_or_memory(self, _b):
        first, second = [r["item"].slug for r in recommend(self.user, limit=ai_picks.CANDIDATES)][-2:]
        raw = ai([{"slug": first, "why": "Para distraerte un rato"}, {"slug": second, "why": "Colores sin reglas"}])
        with patch(CALL, return_value=raw) as call:
            self.get(limit=2)
            data = self.get(limit=2)
            self.assertEqual(call.call_count, 1)
            self.assertEqual(data[0]["slug"], first)
            self.c.post("/api/v1/luna/activity-feedback/", {"activity": first, "liked": True}, format="json")
            self.get(limit=2)
            self.assertEqual(call.call_count, 2)
            Memory.objects.create(user=self.user, kind="like", text="Te gusta dibujar")
            self.get(limit=2)
            self.assertEqual(call.call_count, 3)

    def test_need_screens_keep_mockup_order_and_only_change_why(self, _b):
        expected = [d["slug"] for d in self.rules(need="calm", limit=10)]
        raw = ai([{"slug": "suelta-preocupacion", "why": "Escribir te ayuda a soltar"},
                  {"slug": "respiracion-478", "why": "Te ayudó antes a bajar el ritmo"},
                  {"slug": "juego-palabras", "why": "No es de esta necesidad"}])
        with patch(CALL, return_value=raw) as call:
            data = self.get(need="calm", limit=10)
        self.assertEqual([d["slug"] for d in data], expected)
        whys = {d["slug"]: d["why"] for d in data}
        self.assertEqual(whys["respiracion-478"], "Te ayudó antes a bajar el ritmo")
        self.assertEqual(whys["suelta-preocupacion"], "Escribir te ayuda a soltar")
        self.assertTrue(whys["escaneo-corporal"])  # sin porqué de la IA: el de las reglas
        self.assertIn("no cambies cuáles ni el orden", call.call_args[0][0]["messages"][0]["content"])

    def test_dose_videos_follow_thumbs(self, _b):
        for _ in range(2):
            ActivityFeedback.objects.create(user=self.user, activity="dosis-risa", variant="animales", liked=True)
        ActivityFeedback.objects.create(user=self.user, activity="dosis-risa", variant="fails", liked=False)
        raw = ai(
            [{"slug": "dosis-risa", "why": "Los animales te hacen reír"}],
            [{"category": "animales", "title": "Gatos contra pepinos"},
             {"category": "fails", "title": "No debería salir"},  # la IA lo propone pero es válido: se respeta
             {"category": "inventada", "title": "x"},
             {"category": "standup", "title": "Un chiste de lunes"}],
        )
        with patch(CALL, return_value=raw) as call:
            data = self.get(need="laugh", limit=10)
        prompt = call.call_args[0][0]["messages"][0]["content"]
        self.assertIn("animales: Animales (👍 2, 👎 0)", prompt)
        self.assertIn("fails: Fails (👍 0, 👎 1)", prompt)
        dose = next(d for d in data if d["slug"] == "dosis-risa")
        self.assertEqual([s["category"] for s in dose["steps"]], ["animales", "fails", "standup"])
        first = dose["steps"][0]
        self.assertEqual(first["text"], "Gatos contra pepinos")
        self.assertEqual(set(first), {"text", "subtitle", "illustration", "url", "category"})
        self.assertTrue(first["url"].startswith("https://www.youtube.com/results?search_query="))
        # /content/ reutiliza la dosis personalizada que quedó en caché.
        content = self.c.get("/api/v1/luna/content/", {"need": "laugh"}).data
        self.assertEqual([s["category"] for s in next(i for i in content if i["slug"] == "dosis-risa")["steps"]],
                         ["animales", "fails", "standup"])

    def test_dose_is_completed_with_liked_categories_first(self, _b):
        ActivityFeedback.objects.create(user=self.user, activity="dosis-risa", variant="bebes", liked=True)
        for key in ("animales", "standup", "sketches", "absurdo", "scifi", "fails", "dibujos"):
            ActivityFeedback.objects.create(user=self.user, activity="dosis-risa", variant=key, liked=False)
        raw = ai([], [{"category": "parodias", "title": "Una parodia"}])
        with patch(CALL, return_value=raw):
            data = self.get(need="laugh", limit=10)
        steps = next(d for d in data if d["slug"] == "dosis-risa")["steps"]
        self.assertEqual([s["category"] for s in steps], ["parodias", "bebes", "animales"])

    def test_dose_falls_back_to_fixed_list(self, _b):
        with patch(CALL, side_effect=RuntimeError("caído")):
            data = self.get(need="laugh", limit=10)
        steps = next(d for d in data if d["slug"] == "dosis-risa")["steps"]
        self.assertEqual([s["category"] for s in steps], ["absurdo", "animales", "scifi"])

    def test_dose_feedback_saves_category(self, _b):
        r = self.c.post("/api/v1/luna/activity-feedback/",
                        {"activity": "dosis-risa", "variant": "animales", "need": "laugh", "liked": True, "hide": False},
                        format="json")
        self.assertEqual(r.status_code, 201)
        fb = ActivityFeedback.objects.get(user=self.user)
        self.assertEqual((fb.variant, fb.item.slug), ("animales", "dosis-risa"))
        self.assertEqual(ai_picks.humor_stats(self.user), {"animales": [1, 0]})


class AiOffByDefaultInTestsTests(TestCase):
    def test_disabled_without_setting(self):
        self.assertFalse(ai_picks.ai_enabled())
