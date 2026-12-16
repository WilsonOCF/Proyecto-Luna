"""
Contrato app ⇄ backend: cada endpoint que llama la app Flutter (lueur-diu/frontend),
con el mismo cuerpo que manda y comprobando los campos que la app lee de la
respuesta. Si algo de aquí falla, alguna pantalla de la app falla en vivo.

Fuentes de la app: core/networking/api_endpoints.dart, features/*/data/datasources/*.dart
y features/luna/data/datasources/luna_remote_datasource.dart.
"""

from datetime import timedelta
from unittest.mock import patch

from django.core.management import call_command
from django.test import TestCase
from django.utils import timezone
from rest_framework.test import APIClient

from accounts.models import User
from luna.models import FollowUp, Memory
from therapist.models import JournalEntry

ENTRY_KEYS = {"id", "user_id", "emoji", "thoughts", "ai_response", "created_at", "entry_type", "payload"}
CONTENT_KEYS = {"slug", "kind", "title", "subtitle", "url", "asset", "illustration", "duration_min", "needs", "steps"}
PLAN_KEYS = {"id", "kind", "title", "place", "starts_at", "capacity", "description", "owner_name",
             "members_count", "member_names", "is_member", "is_owner"}


class AppContractTests(TestCase):
    def setUp(self):
        call_command("seed_luna_content", verbosity=0)
        self.user = User.objects.create(email="wilson@example.com", username="wilson", firebase_uid="uid-wilson")
        self.c = APIClient()
        self.c.force_authenticate(self.user)

    def ok(self, response, *codes):
        codes = codes or (200,)
        self.assertIn(response.status_code, codes, f"{response.request['PATH_INFO']}: {response.status_code} {getattr(response, 'data', '')}")
        return response.data

    # ── Cuenta (auth_django_datasource.dart) ──────────────────────────────
    @patch("accounts.views.firebase_auth_admin.verify_id_token",
           return_value={"uid": "uid-nuevo", "email": "nuevo@example.com", "name": "Nuevo"})
    def test_auth_verify(self, _):
        data = self.ok(APIClient().post("/api/v1/auth/verify/", {"firebase_token": "t"}, format="json"))
        self.assertTrue({"email", "firebase_uid", "name", "is_new_user"} <= set(data))

    def test_sync_language_spanish(self):
        self.ok(self.c.patch("/api/v1/accounts/me/", {"preferred_language": "es"}, format="json"))
        self.user.refresh_from_db()
        self.assertEqual(self.user.preferred_language, "es")

    @patch("accounts.services.firebase_auth_admin.delete_user")
    def test_delete_account(self, _):
        data = self.ok(self.c.delete("/api/v1/accounts/delete-account/"))
        self.assertIn("firebase_user_deleted", data["data"])
        self.assertFalse(User.objects.filter(id=self.user.id).exists())

    def test_delete_account_without_service_account(self):
        with patch("core.firebase_auth.PROJECT_ONLY_ID", "proyecto-demo"):
            data = self.ok(self.c.delete("/api/v1/accounts/delete-account/"))
        self.assertFalse(data["data"]["firebase_user_deleted"])  # la app borra Firebase

    # ── Diario y chat (mood_remote_datasource / chat_remote_datasource) ────
    @patch("therapist.views.generate_ai_response", return_value="¡Hola! Te escucho.")
    def test_chat_generate(self, _):
        body = {"user_id": str(self.user.id), "emoji": "😐", "thoughts": "hola Luna",
                "history": [{"role": "user", "content": "antes"}, {"role": "assistant", "content": "ok"}]}
        data = self.ok(self.c.post("/api/v1/companion/generate/", body, format="json"))
        self.assertTrue(ENTRY_KEYS <= set(data))
        self.assertEqual(data["ai_response"], "¡Hola! Te escucho.")

    def test_history_activity_delete(self):
        for t, payload in [("breathing", {"duration_seconds": 60}), ("sudoku", {"solved": True, "duration_seconds": 300, "difficulty": "easy"}),
                           ("drawing", {"thumbnail_url": ""}), ("letter_read", {})]:
            self.ok(self.c.post("/api/v1/companion/activity/", {"entry_type": t, "payload": payload}, format="json"), 200, 201)
        data = self.ok(self.c.get("/api/v1/companion/history/", {"user_id": str(self.user.id)}))
        entries = data if isinstance(data, list) else data["results"]
        self.assertEqual(len(entries), 4)
        self.assertTrue(ENTRY_KEYS <= set(entries[0]))
        self.ok(self.c.delete(f"/api/v1/companion/entries/{entries[0]['id']}/delete/"), 200, 204)
        data = self.ok(self.c.delete("/api/v1/companion/entries/delete-all/", {"confirm": True}, format="json"))
        self.assertIn("deleted_count", data)
        self.assertFalse(JournalEntry.objects.filter(user_id=str(self.user.id)).exists())

    @patch("therapist.views.generate_weekly_letter", return_value="Hola, qué semana bonita. — Luna 🌿")
    def test_weekly_letter(self, _):
        stats_keys = {"entry_count", "dominant_emoji", "streak", "week_start", "week_end"}
        data = self.ok(self.c.get("/api/v1/companion/weekly-letter/"))
        self.assertIsNone(data["letter"])  # aún no hay carta…
        self.assertTrue(stats_keys <= set(data["stats"]))  # …pero la app igual lee stats
        for i in range(3):
            JournalEntry.objects.create(user_id=str(self.user.id), emoji="😊", thoughts=f"día {i}", ai_response="ok")
        data = self.ok(self.c.get("/api/v1/companion/weekly-letter/"))
        self.assertEqual(data["letter"], "Hola, qué semana bonita. — Luna 🌿")
        self.assertTrue(stats_keys <= set(data["stats"]))

    def test_report(self):
        self.ok(self.c.post("/api/v1/companion/report/", {"reported_text": "texto", "reason": "inaccurate"}, format="json"), 200, 201)

    # ── Luna: perfil, onboarding, memoria ───────────────────────────────────
    def test_profile_and_onboarding(self):
        data = self.ok(self.c.get("/api/v1/luna/profile/"))
        self.assertTrue({"learning_enabled", "onboarding_done", "nickname", "checkin_hour", "quiet_start", "quiet_end",
                         "trusted_contact_name", "trusted_contact_phone", "bond_points", "bond_level", "memories_count"} <= set(data))
        self.ok(self.c.patch("/api/v1/luna/profile/", {"checkin_hour": 18, "trusted_contact_name": "Mamá",
                                                       "trusted_contact_phone": "999888777", "learning_enabled": True}, format="json"))
        self.ok(self.c.post("/api/v1/luna/onboarding/", {"nickname": "Wil", "stressors": ["Exámenes"], "likes": ["Ciencia ficción"],
                                                          "checkin_hour": 21}, format="json"), 201)
        self.assertTrue(self.ok(self.c.get("/api/v1/luna/profile/"))["onboarding_done"])

    def test_memory_crud(self):
        m = Memory.objects.create(user=self.user, kind="worry", text="Algo personal", sensitive=True, confirmed=False)
        data = self.ok(self.c.get("/api/v1/luna/memory/"))
        self.assertTrue({"id", "kind", "text", "event_date", "confirmed", "sensitive", "source"} <= set(data[0]))
        self.ok(self.c.post(f"/api/v1/luna/memory/{m.id}/confirm/"))
        self.ok(self.c.patch(f"/api/v1/luna/memory/{m.id}/", {"text": "Algo corregido"}, format="json"))
        self.ok(self.c.delete(f"/api/v1/luna/memory/{m.id}/"), 204)
        Memory.objects.create(user=self.user, kind="like", text="Te gusta el cine")
        self.ok(self.c.delete("/api/v1/luna/memory/"), 204)

    # ── Seguimientos ────────────────────────────────────────────────────────
    def test_followups(self):
        today = timezone.localdate()
        f = FollowUp.objects.create(user=self.user, question="¿Cómo te fue en el examen?", due_date=today)
        f2 = FollowUp.objects.create(user=self.user, question="¿Y el plan?", due_date=today)
        with patch("luna.views.local_today", return_value=today):
            data = self.ok(self.c.get("/api/v1/luna/followups/today/"))
            self.assertTrue({"id", "question", "memory_text"} <= set(data[0]))
            up = self.ok(self.c.get("/api/v1/luna/followups/upcoming/"))
        self.assertTrue({"checkin_hour", "followups"} <= set(up))
        self.assertIn("due_date", up["followups"][0])
        self.ok(self.c.post(f"/api/v1/luna/followups/{f.id}/answer/", {"mood": 5, "text": "Me fue bien"}, format="json"))
        self.ok(self.c.post(f"/api/v1/luna/followups/{f2.id}/dismiss/"), 204)

    # ── Actividades ─────────────────────────────────────────────────────────
    def test_activities(self):
        data = self.ok(self.c.get("/api/v1/luna/recommendations/", {"limit": 3}))
        self.assertEqual(len(data), 3)
        self.assertTrue(CONTENT_KEYS | {"why"} <= set(data[0]))
        for need in ["calm", "laugh", "distract", "sleep", "focus", "energy"]:
            self.assertTrue(self.ok(self.c.get("/api/v1/luna/recommendations/", {"need": need, "limit": 10})), need)
        # Cada actividad sabe qué pantalla abrir en la app.
        known = {"breathing", "sudoku", "draw", "chat", "sounds", "music", "plans", "guided", "story", "dose"}
        for need in ["calm", "laugh", "distract", "sleep", "focus", "energy"]:
            for item in self.ok(self.c.get("/api/v1/luna/recommendations/", {"need": need, "limit": 10})):
                self.assertTrue(item["asset"] in known or item["url"], f"{item['slug']} no abre nada")
                if item["asset"] in ("guided", "dose"):
                    self.assertTrue(item["steps"], f"{item['slug']} sin pasos")
        self.ok(self.c.post("/api/v1/luna/activity-feedback/", {"activity": "respiracion-478", "need": "calm",
                                                                 "mood_before": 2, "mood_after": 4, "hide": False}, format="json"), 201)
        self.ok(self.c.post("/api/v1/luna/activity-feedback/", {"activity": "dosis-risa", "need": "laugh", "liked": True, "hide": False}, format="json"), 201)
        works = self.ok(self.c.get("/api/v1/luna/insights/what-works/"))
        self.assertTrue({"activity", "title", "helped", "total", "rate"} <= set(works[0]))
        self.assertTrue(self.ok(self.c.get("/api/v1/luna/content/", {"need": "sleep"})))

    @patch("therapist.ai_model._call_groq", return_value='{"title": "La noche", "paragraphs": ["a", "b", "c"]}')
    @patch("therapist.groq_budget_guard.check_and_reserve_budget_with_retry", return_value=True)
    def test_story(self, *_):
        data = self.ok(self.c.post("/api/v1/luna/story/"))
        self.assertTrue({"title", "paragraphs"} <= set(data))

    # ── Ayuda y dispositivo ─────────────────────────────────────────────────
    def test_help_and_device(self):
        lines = self.ok(self.c.get("/api/v1/luna/help-lines/", {"country": "PE"}))
        self.assertTrue({"name", "number", "description", "is_emergency"} <= set(lines[0]))
        self.ok(self.c.post("/api/v1/luna/devices/", {"token": "abc", "platform": "android"}, format="json"), 204)

    # ── Planes ──────────────────────────────────────────────────────────────
    def test_plans_full_flow(self):
        other = User.objects.create(email="m@example.com", username="m", firebase_uid="uid-m")
        oc = APIClient()
        oc.force_authenticate(other)
        starts = (timezone.now() + timedelta(days=2)).isoformat()
        created = self.ok(self.c.post("/api/v1/luna/plans/", {
            "kind": "cine", "title": "Ver Dune 3", "place": "Cineplanet Centro", "starts_at": starts,
            "capacity": 4, "description": "¿Quién se anima?", "public_place_ack": True}, format="json"), 201)
        self.assertTrue(PLAN_KEYS <= set(created))
        pid = created["id"]
        self.assertTrue(self.ok(self.c.get("/api/v1/luna/plans/")))
        self.assertTrue(self.ok(self.c.get("/api/v1/luna/plans/", {"kind": "cine"})))
        self.ok(oc.get(f"/api/v1/luna/plans/{pid}/"))
        self.assertTrue(self.ok(oc.post(f"/api/v1/luna/plans/{pid}/join/"))["is_member"])
        msg = self.ok(oc.post(f"/api/v1/luna/plans/{pid}/messages/", {"text": "¡Hola!"}, format="json"), 201)
        self.assertTrue({"id", "text", "author", "is_mine", "created_at"} <= set(msg))
        self.assertEqual(len(self.ok(self.c.get(f"/api/v1/luna/plans/{pid}/messages/"))), 1)
        self.ok(oc.post(f"/api/v1/luna/plans/{pid}/leave/"))
        self.ok(oc.post(f"/api/v1/luna/plans/{pid}/report/", {"reason": "Parece falso", "block": True}, format="json"), 204)
        self.ok(self.c.delete(f"/api/v1/luna/plans/{pid}/"), 204)
