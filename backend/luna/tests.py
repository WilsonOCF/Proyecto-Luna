from datetime import date, timedelta
from unittest.mock import patch

from django.test import TestCase
from django.utils import timezone
from rest_framework.test import APIClient

from accounts.models import User
from therapist.crisis_es import contains_crisis_language_es

from .memory import (
    build_memory_context, extract_memories, format_memories, parse_extraction, save_memories,
    select_memories,
)
from .models import (
    ActivityFeedback, ContentItem, FollowUp, FollowUpStatus, HelpLine, Memory, MemoryKind, Plan,
    PlanStatus,
)
from .recommender import recommend, what_works


def make_user(email="ana@example.com"):
    return User.objects.create(email=email, username=email.split("@")[0])


class SpanishCrisisDetectionTests(TestCase):
    def test_detects_direct_and_accented_phrases(self):
        for text in ["ya no quiero vivir", "Quiero MORIRME", "pienso en suicidarme", "quiero hacerme daño", "me quiero quitar la vida"]:
            self.assertTrue(contains_crisis_language_es(text), text)

    def test_ignores_everyday_idioms(self):
        for text in ["me muero de risa", "no quiero morir de aburrimiento en clase", "vimos escuadrón suicida", "el examen me mató"]:
            self.assertFalse(contains_crisis_language_es(text), text)

    def test_generate_endpoint_returns_peru_crisis_response_for_spanish(self):
        user = make_user()
        user.preferred_language = "es"
        user.save()
        client = APIClient()
        client.force_authenticate(user)
        with patch("therapist.views.generate_ai_response") as mock_ai:
            r = client.post("/api/v1/companion/generate/", {"emoji": "😔", "thoughts": "no quiero vivir más"}, format="json")
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.data["crisis_flagged"])
        self.assertIn("113", r.data["ai_response"])
        mock_ai.assert_not_called()


class ParseExtractionTests(TestCase):
    def test_valid_json_is_cleaned(self):
        raw = '{"memories": [{"kind": "event", "text": "Tienes examen de cálculo", "event_date": "2026-12-17", "importance": 9, "sensitive": false, "followup_question": "¿Cómo te fue en el examen?", "update_id": null}]}'
        items = parse_extraction(raw)
        self.assertEqual(len(items), 1)
        self.assertEqual(items[0]["event_date"], date(2026, 12, 17))
        self.assertEqual(items[0]["importance"], 5)  # acotado a 1..5

    def test_invalid_kind_and_garbage_are_dropped(self):
        self.assertEqual(parse_extraction("no es json"), [])
        self.assertEqual(parse_extraction('{"memories": [{"kind": "secret", "text": "algo"}]}'), [])
        self.assertEqual(parse_extraction('{"memories": "x"}'), [])

    def test_code_fences_are_tolerated(self):
        raw = '```json\n{"memories": [{"kind": "like", "text": "Te gusta la ciencia ficción"}]}\n```'
        self.assertEqual(parse_extraction(raw)[0]["kind"], "like")

    def test_event_date_only_kept_for_events(self):
        raw = '{"memories": [{"kind": "like", "text": "Te gusta el cine", "event_date": "2026-12-20"}]}'
        self.assertIsNone(parse_extraction(raw)[0]["event_date"])


class SaveMemoriesTests(TestCase):
    def setUp(self):
        self.user = make_user()

    def test_event_creates_followup_next_day(self):
        save_memories(self.user, [{"kind": "event", "text": "Tienes examen de cálculo", "event_date": date(2026, 12, 17),
                                   "importance": 4, "sensitive": False, "followup_question": "¿Cómo te fue en el examen?"}])
        f = FollowUp.objects.get(user=self.user)
        self.assertEqual(f.due_date, date(2026, 12, 18))
        self.assertEqual(f.question, "¿Cómo te fue en el examen?")

    def test_duplicates_are_merged(self):
        item = {"kind": "like", "text": "Te gusta la ciencia ficción", "importance": 2, "sensitive": False}
        save_memories(self.user, [item])
        save_memories(self.user, [{**item, "text": "te gusta la ciencia ficción!", "importance": 4}])
        self.assertEqual(Memory.objects.filter(user=self.user).count(), 1)
        self.assertEqual(Memory.objects.get(user=self.user).importance, 4)

    def test_sensitive_memories_start_unconfirmed_and_stay_out_of_prompt(self):
        save_memories(self.user, [{"kind": "worry", "text": "Tus papás discuten mucho", "importance": 4, "sensitive": True}])
        m = Memory.objects.get(user=self.user)
        self.assertFalse(m.confirmed)
        self.assertEqual(select_memories(self.user, "hola"), [])

    @patch("therapist.ai_model._call_groq")
    @patch("therapist.groq_budget_guard.check_and_reserve_budget_with_retry", return_value=True)
    def test_extraction_respects_learning_switch(self, _budget, mock_call):
        from .memory import get_profile
        p = get_profile(self.user)
        p.learning_enabled = False
        p.save()
        self.assertEqual(extract_memories(self.user, [{"role": "user", "content": "tengo examen el jueves"}]), [])
        mock_call.assert_not_called()

    @patch("therapist.ai_model._call_groq", return_value='{"memories": [{"kind": "person", "text": "Tu perro se llama Toby", "importance": 3}]}')
    @patch("therapist.groq_budget_guard.check_and_reserve_budget_with_retry", return_value=True)
    def test_extraction_saves_and_skips_crisis_turns(self, _budget, mock_call):
        extract_memories(self.user, [
            {"role": "user", "content": "mi perro Toby me hace reír"},
            {"role": "user", "content": "a veces no quiero vivir"},
        ])
        self.assertTrue(Memory.objects.filter(user=self.user, text="Tu perro se llama Toby").exists())
        sent = mock_call.call_args[0][0]["messages"][1]["content"]
        self.assertNotIn("no quiero vivir", sent)


class MemoryContextTests(TestCase):
    def test_relative_dates_and_ranking(self):
        user = make_user()
        today = date(2026, 12, 16)
        Memory.objects.create(user=user, kind=MemoryKind.EVENT, text="Tienes examen de cálculo", event_date=today + timedelta(days=1), importance=3)
        Memory.objects.create(user=user, kind=MemoryKind.FACT, text="Vives en Lima", importance=1)
        chosen = select_memories(user, "", today=today)
        self.assertEqual(chosen[0].text, "Tienes examen de cálculo")
        self.assertIn("(es mañana)", format_memories(chosen, today))

    def test_empty_context_when_nothing_known(self):
        self.assertEqual(build_memory_context(make_user(), "hola"), "")


class MemoryApiTests(TestCase):
    def setUp(self):
        self.user = make_user()
        self.other = make_user("otro@example.com")
        self.client = APIClient()
        self.client.force_authenticate(self.user)

    def test_list_edit_delete_and_forget_all(self):
        m = Memory.objects.create(user=self.user, kind="like", text="Te gusta el lo-fi")
        Memory.objects.create(user=self.other, kind="like", text="Ajeno")
        self.assertEqual(len(self.client.get("/api/v1/luna/memory/").data), 1)
        r = self.client.patch(f"/api/v1/luna/memory/{m.id}/", {"text": "Te gusta el jazz"}, format="json")
        self.assertEqual(r.data["text"], "Te gusta el jazz")
        self.assertEqual(self.client.delete(f"/api/v1/luna/memory/{m.id}/").status_code, 204)
        Memory.objects.create(user=self.user, kind="like", text="Otra cosa")
        self.client.delete("/api/v1/luna/memory/")
        self.assertFalse(Memory.objects.filter(user=self.user).exists())
        self.assertTrue(Memory.objects.filter(user=self.other).exists())

    def test_cannot_touch_someone_elses_memory(self):
        m = Memory.objects.create(user=self.other, kind="like", text="Ajeno")
        self.assertEqual(self.client.delete(f"/api/v1/luna/memory/{m.id}/").status_code, 404)

    def test_onboarding_creates_memories_and_profile(self):
        r = self.client.post("/api/v1/luna/onboarding/", {
            "nickname": "Wil", "stressors": ["Exámenes"], "likes": ["Películas sci-fi", "Música lo-fi"], "checkin_hour": 21,
        }, format="json")
        self.assertEqual(r.status_code, 201)
        self.assertTrue(r.data["profile"]["onboarding_done"])
        self.assertEqual(Memory.objects.filter(user=self.user, source="onboarding").count(), 3)

    def test_followups_today_and_answer(self):
        with patch("luna.views.local_today", return_value=date(2026, 12, 18)):
            f = FollowUp.objects.create(user=self.user, question="¿Cómo te fue?", due_date=date(2026, 12, 18))
            data = self.client.get("/api/v1/luna/followups/today/").data
        self.assertEqual(data[0]["id"], f.id)
        r = self.client.post(f"/api/v1/luna/followups/{f.id}/answer/", {"mood": 4, "text": "bien"}, format="json")
        self.assertEqual(r.data["status"], FollowUpStatus.ANSWERED)


class RecommendationTests(TestCase):
    def setUp(self):
        self.user = make_user()
        ContentItem.objects.create(slug="respiracion-478", kind="activity", title="Respiración", needs=["calm", "sleep"], tags=["respirar"])
        ContentItem.objects.create(slug="lofi-estudiar", kind="playlist", title="Lo-fi", needs=["focus"], tags=["lo-fi"])
        ContentItem.objects.create(slug="lluvia", kind="sound", title="Lluvia", needs=["calm"], tags=["lluvia"])

    def test_need_filter_and_effectiveness_ranking(self):
        for _ in range(3):
            ActivityFeedback.objects.create(user=self.user, activity="lluvia", mood_before=2, mood_after=4)
        ActivityFeedback.objects.filter(user=self.user).update(created_at=timezone.now() - timedelta(days=2))
        recs = recommend(self.user, need="calm")
        self.assertEqual([r["item"].slug for r in recs], ["lluvia", "respiracion-478"])
        self.assertIn("te ayudó 3 de 3", recs[0]["why"].lower())

    def test_hidden_items_are_never_recommended(self):
        ActivityFeedback.objects.create(user=self.user, activity="lluvia", hide=True)
        self.assertNotIn("lluvia", [r["item"].slug for r in recommend(self.user, need="calm")])

    def test_likes_boost_matching_tags(self):
        Memory.objects.create(user=self.user, kind="habit", text="Estudias con música lo-fi")
        recs = recommend(self.user)
        self.assertEqual(recs[0]["item"].slug, "lofi-estudiar")

    def test_what_works_rates(self):
        ActivityFeedback.objects.create(user=self.user, activity="lluvia", mood_before=2, mood_after=4)
        ActivityFeedback.objects.create(user=self.user, activity="lluvia", mood_before=3, mood_after=3)
        self.assertEqual(what_works(self.user)[0]["rate"], 0.5)

    def test_feedback_endpoint_and_bond(self):
        client = APIClient()
        client.force_authenticate(self.user)
        r = client.post("/api/v1/luna/activity-feedback/", {"activity": "lluvia", "need": "calm", "mood_before": 2, "mood_after": 4}, format="json")
        self.assertEqual(r.status_code, 201)
        self.assertEqual(client.get("/api/v1/luna/profile/").data["bond_points"], 2)


class PlanTests(TestCase):
    def setUp(self):
        self.owner = make_user("org@example.com")
        self.client = APIClient()
        self.client.force_authenticate(self.owner)
        self.future = (timezone.now() + timedelta(days=2)).isoformat()

    def _create(self, **kw):
        data = {"kind": "cine", "title": "Ver Dune 3", "place": "Cineplanet Centro", "starts_at": self.future,
                "capacity": 2, "public_place_ack": True, **kw}
        return self.client.post("/api/v1/luna/plans/", data, format="json")

    def test_create_requires_public_place_ack(self):
        self.assertEqual(self._create(public_place_ack=False).status_code, 400)
        r = self._create()
        self.assertEqual(r.status_code, 201)
        self.assertTrue(r.data["is_owner"])
        self.assertEqual(r.data["members_count"], 1)

    def test_moderation_blocks_forbidden_content(self):
        self.assertEqual(self._create(description="vendo marihuana").status_code, 400)

    def test_join_respects_capacity(self):
        plan_id = self._create().data["id"]
        a, b = APIClient(), APIClient()
        a.force_authenticate(make_user("a@example.com"))
        b.force_authenticate(make_user("b@example.com"))
        self.assertEqual(a.post(f"/api/v1/luna/plans/{plan_id}/join/").status_code, 200)
        self.assertEqual(b.post(f"/api/v1/luna/plans/{plan_id}/join/").status_code, 409)

    def test_chat_only_for_members(self):
        plan_id = self._create().data["id"]
        outsider = APIClient()
        outsider.force_authenticate(make_user("x@example.com"))
        self.assertEqual(outsider.get(f"/api/v1/luna/plans/{plan_id}/messages/").status_code, 403)
        r = self.client.post(f"/api/v1/luna/plans/{plan_id}/messages/", {"text": "¿Nos vemos en la entrada?"}, format="json")
        self.assertEqual(r.status_code, 201)

    def test_three_reports_hide_plan_and_block_hides_owner(self):
        plan_id = self._create().data["id"]
        for i in range(3):
            c = APIClient()
            c.force_authenticate(make_user(f"r{i}@example.com"))
            c.post(f"/api/v1/luna/plans/{plan_id}/report/", {"reason": "raro", "block": True}, format="json")
        self.assertEqual(Plan.objects.get(id=plan_id).status, PlanStatus.HIDDEN)

    def test_help_lines(self):
        HelpLine.objects.create(country="PE", name="Línea 113", number="113")
        self.assertEqual(self.client.get("/api/v1/luna/help-lines/?country=pe").data[0]["number"], "113")


class ProviderPayloadTests(TestCase):
    @patch("therapist.ai_model.requests.post")
    def test_reasoning_effort_removed_for_non_gpt_oss_models(self, mock_post):
        from therapist import ai_model
        mock_post.return_value.json.return_value = {"choices": [{"message": {"content": "hola"}}]}
        with patch.object(ai_model, "_SUPPORTS_REASONING_EFFORT", False):
            ai_model._call_groq({"model": "deepseek-chat", "reasoning_effort": "low", "messages": []})
        self.assertNotIn("reasoning_effort", mock_post.call_args.kwargs["json"])


class CatalogMatchesMockupTests(TestCase):
    """Cada necesidad muestra exactamente lo del mockup, en su orden."""

    EXPECTED = {
        "calm": ["Respiración 4-7-8", "Mezcla de lluvia y fogata", "Escaneo corporal guiado", "Suelta lo que te preocupa"],
        "laugh": ["Dosis de risa: 3 videos", "Animales haciendo cosas raras", "Stand-up corto"],
        "distract": ["Dibujo libre", "Juego de palabras con Luna"],
        "sleep": ["Piano suave para dormir", "Historia de Luna para dormir", "Sonidos para dormir", "Respiración lenta"],
        "focus": ["Lo-fi para estudiar", "Tu música con Luna", "Estudiar con alguien"],
        "energy": ["Estiramientos", "Caminata corta"],
    }

    def test_each_need_lists_mockup_items_in_order(self):
        from django.core.management import call_command
        call_command("seed_luna_content", verbosity=0)
        user = make_user()
        ActivityFeedback.objects.create(user=user, activity="caminata-corta", mood_before=1, mood_after=5)
        client = APIClient()
        client.force_authenticate(user)
        for need, titles in self.EXPECTED.items():
            data = client.get(f"/api/v1/luna/recommendations/?need={need}&limit=10").data
            self.assertEqual([d["title"] for d in data], titles, need)


class StoryAndUpcomingTests(TestCase):
    def setUp(self):
        self.user = make_user()
        self.client = APIClient()
        self.client.force_authenticate(self.user)

    @patch("therapist.ai_model._call_groq", return_value='{"title": "El gato y la luna", "paragraphs": ["Uno.", "Dos.", "Tres.", "Cuatro."]}')
    @patch("therapist.groq_budget_guard.check_and_reserve_budget_with_retry", return_value=True)
    def test_story_uses_ai(self, _b, mock_call):
        Memory.objects.create(user=self.user, kind="person", text="Tu perro se llama Toby")
        r = self.client.post("/api/v1/luna/story/")
        self.assertEqual(r.data["title"], "El gato y la luna")
        self.assertIn("Toby", mock_call.call_args[0][0]["messages"][0]["content"])

    @patch("therapist.ai_model._call_groq", side_effect=RuntimeError("caído"))
    @patch("therapist.groq_budget_guard.check_and_reserve_budget_with_retry", return_value=True)
    def test_story_never_fails(self, _b, _c):
        r = self.client.post("/api/v1/luna/story/")
        self.assertEqual(r.status_code, 200)
        self.assertGreaterEqual(len(r.data["paragraphs"]), 3)

    def test_upcoming_followups(self):
        with patch("luna.views.local_today", return_value=date(2026, 12, 16)):
            FollowUp.objects.create(user=self.user, question="¿Cómo te fue?", due_date=date(2026, 12, 18))
            FollowUp.objects.create(user=self.user, question="Viejo", due_date=date(2026, 12, 1))
            data = self.client.get("/api/v1/luna/followups/upcoming/").data
        self.assertEqual([f["question"] for f in data["followups"]], ["¿Cómo te fue?"])
        self.assertEqual(data["checkin_hour"], 21)

    def test_guided_steps_seeded(self):
        from django.core.management import call_command
        call_command("seed_luna_content", verbosity=0)
        item = ContentItem.objects.get(slug="escaneo-corporal")
        self.assertEqual(item.asset, "guided")
        self.assertGreater(len(item.steps), 5)
        self.assertEqual(len(ContentItem.objects.get(slug="dosis-risa").steps), 3)


class PlanContactPhoneTests(TestCase):
    def test_phone_visible_only_to_owner_and_members(self):
        owner, guest, member = make_user("o@example.com"), make_user("g@example.com"), make_user("m@example.com")
        oc, gc, mc = APIClient(), APIClient(), APIClient()
        oc.force_authenticate(owner); gc.force_authenticate(guest); mc.force_authenticate(member)
        r = oc.post("/api/v1/luna/plans/", {"kind": "cine", "title": "Ver Dune", "place": "Cine centro",
            "starts_at": (timezone.now() + timedelta(days=1)).isoformat(), "capacity": 4,
            "contact_phone": "+51 987 654 321", "public_place_ack": True}, format="json")
        self.assertEqual(r.status_code, 201)
        pid = r.data["id"]
        self.assertEqual(r.data["contact_phone"], "+51 987 654 321")
        outsider = gc.get(f"/api/v1/luna/plans/{pid}/").data
        self.assertEqual(outsider["contact_phone"], "")
        self.assertTrue(outsider["has_contact_phone"])
        self.assertEqual(mc.post(f"/api/v1/luna/plans/{pid}/join/").data["contact_phone"], "+51 987 654 321")

    def test_invalid_phone_rejected_and_optional(self):
        c = APIClient(); c.force_authenticate(make_user())
        base = {"kind": "cine", "title": "Ver Dune", "place": "Cine centro",
                "starts_at": (timezone.now() + timedelta(days=1)).isoformat(), "capacity": 4, "public_place_ack": True}
        self.assertEqual(c.post("/api/v1/luna/plans/", {**base, "contact_phone": "llámame"}, format="json").status_code, 400)
        r = c.post("/api/v1/luna/plans/", base, format="json")
        self.assertEqual(r.status_code, 201)
        self.assertFalse(r.data["has_contact_phone"])


class PlanNewForMeTests(TestCase):
    def test_only_new_plans_matching_interests(self):
        me, other = make_user("me@example.com"), make_user("ot@example.com")
        Memory.objects.create(user=me, kind="like", text="Te gusta: Películas")
        since = timezone.now() - timedelta(minutes=1)
        soon = timezone.now() + timedelta(days=1)
        Plan.objects.create(owner=other, kind="cine", title="Ver Dune", place="Cine", starts_at=soon)
        Plan.objects.create(owner=other, kind="deportes", title="Fútbol 5", place="Cancha", starts_at=soon)
        Plan.objects.create(owner=me, kind="cine", title="El mío", place="Cine", starts_at=soon)
        c = APIClient(); c.force_authenticate(me)
        data = c.get("/api/v1/luna/plans/new-for-me/", {"since": since.isoformat()}).data
        self.assertEqual([p["title"] for p in data["plans"]], ["Ver Dune"])
        self.assertEqual(data["plans"][0]["reason"], "Te gusta: Películas")
        later = c.get("/api/v1/luna/plans/new-for-me/", {"since": data["checked_at"]}).data
        self.assertEqual(later["plans"], [])


class GuestModeTests(TestCase):
    def test_guest_uses_luna_but_not_plans(self):
        r = APIClient().post("/api/v1/auth/guest/", {}, format="json")
        self.assertEqual(r.status_code, 201)
        token = r.data["guest_token"]
        c = APIClient(HTTP_AUTHORIZATION=f"Guest {token}")
        self.assertEqual(c.get("/api/v1/luna/profile/").status_code, 200)
        self.assertEqual(c.get("/api/v1/luna/recommendations/").status_code, 200)
        self.assertEqual(c.get("/api/v1/companion/history/").status_code, 200)
        self.assertEqual(c.get("/api/v1/luna/plans/").status_code, 403)
        again = APIClient().post("/api/v1/auth/guest/", {"guest_token": token}, format="json")
        self.assertEqual(again.status_code, 200)
        self.assertEqual(again.data["user_id"], r.data["user_id"])

    def test_bad_guest_token_rejected(self):
        self.assertEqual(APIClient(HTTP_AUTHORIZATION="Guest falso").get("/api/v1/luna/profile/").status_code, 401)
