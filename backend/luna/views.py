import re
from datetime import timedelta

from django.db import transaction
from django.db.models import F
from django.shortcuts import get_object_or_404
from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from core.guest_auth import NotGuest
from therapist.crisis_all import contains_any_crisis_language

from .memory import get_profile, local_today, save_onboarding
from .models import (
    ActivityFeedback, ContentItem, DeviceToken, FollowUp, FollowUpStatus, HelpLine, LunaProfile,
    Memory, MemorySource, Plan, PlanMember, PlanMessage, PlanReport, PlanStatus, UserBlock,
)
from .ai_picks import DOSE_SLUG, cached_dose_steps, personalize
from .recommender import what_works
from .story import generate_story
from .serializers import (
    ActivityFeedbackSerializer, ContentItemSerializer, DeviceTokenSerializer, FollowUpAnswerSerializer,
    FollowUpSerializer, HelpLineSerializer, LunaProfileSerializer, MemoryCreateSerializer,
    MemorySerializer, OnboardingSerializer, PlanCreateSerializer, PlanMessageSerializer, PlanSerializer,
)

TAG = ["Luna"]


def add_bond(user, points):
    LunaProfile.objects.get_or_create(user=user)
    LunaProfile.objects.filter(user=user).update(bond_points=F("bond_points") + points)


# ── Perfil / ajustes ─────────────────────────────────────────────────────────
class ProfileView(APIView):
    @extend_schema(tags=TAG, summary="Ajustes de Luna y nivel de vínculo", responses=LunaProfileSerializer)
    def get(self, request):
        return Response(LunaProfileSerializer(get_profile(request.user)).data)

    @extend_schema(tags=TAG, request=LunaProfileSerializer, responses=LunaProfileSerializer)
    def patch(self, request):
        s = LunaProfileSerializer(get_profile(request.user), data=request.data, partial=True)
        s.is_valid(raise_exception=True)
        s.save()
        return Response(s.data)


class OnboardingView(APIView):
    @extend_schema(tags=TAG, summary="Guarda lo que la persona contó al conocer a Luna", request=OnboardingSerializer)
    def post(self, request):
        s = OnboardingSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        d = s.validated_data
        memories = save_onboarding(request.user, d.get("nickname", ""), d["stressors"], d["likes"], d.get("checkin_hour"))
        return Response({
            "profile": LunaProfileSerializer(get_profile(request.user)).data,
            "memories": MemorySerializer(memories, many=True).data,
        }, status=status.HTTP_201_CREATED)


# ── Memoria ──────────────────────────────────────────────────────────────────
class MemoryListView(APIView):
    @extend_schema(tags=TAG, summary="Lo que Luna recuerda", responses=MemorySerializer(many=True))
    def get(self, request):
        return Response(MemorySerializer(Memory.objects.filter(user=request.user), many=True).data)

    @extend_schema(tags=TAG, summary="Añadir un recuerdo a mano", request=MemoryCreateSerializer, responses=MemorySerializer)
    def post(self, request):
        s = MemoryCreateSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        m = s.save(user=request.user, source=MemorySource.MANUAL)
        return Response(MemorySerializer(m).data, status=status.HTTP_201_CREATED)

    @extend_schema(tags=TAG, summary="Olvidar todo")
    def delete(self, request):
        with transaction.atomic():
            Memory.objects.filter(user=request.user).delete()
            FollowUp.objects.filter(user=request.user).delete()
            type(request.user).objects.filter(id=request.user.id).update(memory_summary="", memory_updated_at=timezone.now())
        return Response(status=status.HTTP_204_NO_CONTENT)


class MemoryDetailView(APIView):
    @extend_schema(tags=TAG, summary="Corregir un recuerdo", request=MemorySerializer, responses=MemorySerializer)
    def patch(self, request, memory_id):
        m = get_object_or_404(Memory, id=memory_id, user=request.user)
        s = MemorySerializer(m, data=request.data, partial=True)
        s.is_valid(raise_exception=True)
        s.save()
        return Response(s.data)

    @extend_schema(tags=TAG, summary="Olvidar un recuerdo")
    def delete(self, request, memory_id):
        get_object_or_404(Memory, id=memory_id, user=request.user).delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


class MemoryConfirmView(APIView):
    @extend_schema(tags=TAG, summary="Confirmar un recuerdo sensible", responses=MemorySerializer)
    def post(self, request, memory_id):
        m = get_object_or_404(Memory, id=memory_id, user=request.user)
        m.confirmed = True
        m.save(update_fields=["confirmed", "updated_at"])
        return Response(MemorySerializer(m).data)


# ── Seguimientos ─────────────────────────────────────────────────────────────
class FollowUpTodayView(APIView):
    @extend_schema(tags=TAG, summary="Seguimientos para hoy (tarjeta 'Luna se acordó')", responses=FollowUpSerializer(many=True))
    def get(self, request):
        today = local_today(get_profile(request.user))
        qs = FollowUp.objects.filter(
            user=request.user, due_date__lte=today, due_date__gte=today - timedelta(days=3),
            status__in=[FollowUpStatus.PENDING, FollowUpStatus.SENT],
        ).select_related("memory")[:3]
        return Response(FollowUpSerializer(qs, many=True).data)


class FollowUpUpcomingView(APIView):
    @extend_schema(tags=TAG, summary="Seguimientos próximos (para programar recordatorios en el teléfono)")
    def get(self, request):
        profile = get_profile(request.user)
        today = local_today(profile)
        qs = FollowUp.objects.filter(
            user=request.user, status=FollowUpStatus.PENDING,
            due_date__gte=today, due_date__lte=today + timedelta(days=14),
        ).select_related("memory")[:20]
        return Response({
            "checkin_hour": profile.checkin_hour,
            "quiet_start": profile.quiet_start,
            "quiet_end": profile.quiet_end,
            "followups": FollowUpSerializer(qs, many=True).data,
        })


class StoryView(APIView):
    @extend_schema(tags=TAG, summary="Historia para dormir escrita por Luna (IA, personalizada)")
    def post(self, request):
        return Response(generate_story(request.user))


class FollowUpAnswerView(APIView):
    @extend_schema(tags=TAG, summary="Responder a un seguimiento", request=FollowUpAnswerSerializer, responses=FollowUpSerializer)
    def post(self, request, followup_id):
        f = get_object_or_404(FollowUp, id=followup_id, user=request.user)
        s = FollowUpAnswerSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        f.answer_mood = s.validated_data.get("mood")
        f.answer_text = s.validated_data.get("text", "")
        f.status = FollowUpStatus.ANSWERED
        f.save()
        add_bond(request.user, 3)
        return Response(FollowUpSerializer(f).data)


class FollowUpDismissView(APIView):
    @extend_schema(tags=TAG, summary="Descartar un seguimiento")
    def post(self, request, followup_id):
        f = get_object_or_404(FollowUp, id=followup_id, user=request.user)
        f.status = FollowUpStatus.CANCELLED
        f.save(update_fields=["status"])
        return Response(status=status.HTTP_204_NO_CONTENT)


# ── Actividades ──────────────────────────────────────────────────────────────
class ContentListView(APIView):
    @extend_schema(tags=TAG, summary="Catálogo de actividades, sonidos, videos y playlists", responses=ContentItemSerializer(many=True))
    def get(self, request):
        qs = ContentItem.objects.filter(is_active=True)
        kind = request.query_params.get("kind")
        need = request.query_params.get("need")
        items = [i for i in qs if (not kind or i.kind == kind) and (not need or need in i.needs)]
        data = ContentItemSerializer(items, many=True).data
        for item, row in zip(items, data):
            if item.slug == DOSE_SLUG:
                row["steps"] = cached_dose_steps(request.user, item)
        return Response(data)


class RecommendationsView(APIView):
    @extend_schema(tags=TAG, summary="Lo que Luna te sugiere ahora (elegido por la IA, con el porqué)")
    def get(self, request):
        need = request.query_params.get("need") or None
        try:
            limit = min(10, max(1, int(request.query_params.get("limit", 3))))
        except ValueError:
            limit = 3
        # Con `need` las actividades y su orden son fijos (mockup); la IA solo
        # escribe el porqué. Sin `need` la IA elige entre los candidatos.
        recs = personalize(request.user, need=need, limit=limit)
        return Response([
            {**ContentItemSerializer(r["item"]).data, "steps": r["steps"], "why": r["why"]} for r in recs
        ])


class ActivityFeedbackView(APIView):
    @extend_schema(tags=TAG, summary="Antes/después, me gustó o 'no me recomiendes esto'", request=ActivityFeedbackSerializer, responses=ActivityFeedbackSerializer)
    def post(self, request):
        s = ActivityFeedbackSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        item = ContentItem.objects.filter(slug=s.validated_data["activity"]).first()
        fb = s.save(user=request.user, item=item)
        add_bond(request.user, 2)
        return Response(ActivityFeedbackSerializer(fb).data, status=status.HTTP_201_CREATED)


class WhatWorksView(APIView):
    @extend_schema(tags=TAG, summary="Lo que te funciona (según tus antes/después)")
    def get(self, request):
        return Response(what_works(request.user))


# ── Notificaciones y ayuda ───────────────────────────────────────────────────
class DeviceTokenView(APIView):
    @extend_schema(tags=TAG, summary="Registrar el token de notificaciones del dispositivo", request=DeviceTokenSerializer)
    def post(self, request):
        s = DeviceTokenSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        DeviceToken.objects.update_or_create(
            token=s.validated_data["token"],
            defaults={"user": request.user, "platform": s.validated_data["platform"]},
        )
        return Response(status=status.HTTP_204_NO_CONTENT)


class HelpLinesView(APIView):
    @extend_schema(tags=TAG, summary="Líneas de ayuda por país", responses=HelpLineSerializer(many=True))
    def get(self, request):
        country = (request.query_params.get("country") or "PE").upper()[:2]
        return Response(HelpLineSerializer(HelpLine.objects.filter(country=country, is_active=True), many=True).data)


# ── Planes ───────────────────────────────────────────────────────────────────

_BLOCKED_WORDS = re.compile(r"\b(sexo|nudes|desnud|droga|coca[ií]na|marihuana|arma|apuesta|dinero f[aá]cil)\w*", re.IGNORECASE)
REPORTS_TO_HIDE = 3


def _moderation_problem(text):
    if contains_any_crisis_language(text):
        return "Parece que estás pasando por algo difícil. Antes de crear un plan, ¿hablamos con Luna o vemos ayuda?"
    if _BLOCKED_WORDS.search(text):
        return "El plan tiene contenido que no está permitido en Luna."
    return None


def _visible_plans(user):
    blocked = set(UserBlock.objects.filter(blocker=user).values_list("blocked_id", flat=True))
    blocked |= set(UserBlock.objects.filter(blocked=user).values_list("blocker_id", flat=True))
    return Plan.objects.filter(status=PlanStatus.OPEN).exclude(owner_id__in=blocked)


# Palabras de los gustos (recuerdos) que indican interés por cada tipo de plan.
PLAN_INTEREST_WORDS = {
    "cine": ["película", "pelicula", "cine", "ciencia ficción", "ciencia ficcion", "series", "anime"],
    "teatro": ["teatro", "obra", "musical", "actuar"],
    "estudio": ["estudiar", "estudio", "examen", "curso", "universidad", "leer", "libro"],
    "aire_libre": ["caminar", "naturaleza", "parque", "salir", "aire libre", "senderismo", "playa"],
    "comida": ["comer", "comida", "pizza", "café", "cafe", "cocinar", "restaurante"],
    "musica": ["música", "musica", "concierto", "canción", "cancion", "lo-fi", "banda"],
    "deportes": ["deporte", "fútbol", "futbol", "correr", "gym", "vóley", "voley", "básquet", "basquet"],
    "juegos": ["juego", "videojuego", "juegos de mesa", "gamer", "jugar"],
}


def _plan_interest_reason(user, kind):
    """Devuelve el gusto que hace relevante el plan, o None."""
    words = PLAN_INTEREST_WORDS.get(kind, [])
    for text in Memory.objects.filter(
        user=user, confirmed=True, kind__in=["like", "habit"]
    ).values_list("text", flat=True):
        low = text.lower()
        if any(w in low for w in words):
            return text
    return None


class PlanNewForMeView(APIView):
    permission_classes = [NotGuest]

    @extend_schema(tags=TAG, summary="Planes nuevos que coinciden con tus gustos (para avisar en el teléfono)")
    def get(self, request):
        from django.utils.dateparse import parse_datetime

        since = parse_datetime(request.query_params.get("since") or "") or timezone.now() - timedelta(days=1)
        if timezone.is_naive(since):
            since = timezone.make_aware(since)
        qs = (
            _visible_plans(request.user)
            .filter(created_at__gt=since, starts_at__gte=timezone.now())
            .exclude(owner=request.user)
            .exclude(members__user=request.user)
            .select_related("owner")
            .order_by("-created_at")[:20]
        )
        out = []
        for plan in qs:
            reason = _plan_interest_reason(request.user, plan.kind)
            if reason is None:
                continue
            data = PlanSerializer(plan, context={"request": request}).data
            data["reason"] = reason
            out.append(data)
        return Response({"checked_at": timezone.now().isoformat(), "plans": out[:3]})


class PlanListView(APIView):
    permission_classes = [NotGuest]

    @extend_schema(tags=TAG, summary="Planes próximos", responses=PlanSerializer(many=True))
    def get(self, request):
        qs = _visible_plans(request.user).filter(starts_at__gte=timezone.now() - timedelta(hours=2))
        kind = request.query_params.get("kind")
        if kind:
            qs = qs.filter(kind=kind)
        if request.query_params.get("mine") == "1":
            qs = qs.filter(members__user=request.user)
        return Response(PlanSerializer(qs.select_related("owner")[:50], many=True, context={"request": request}).data)

    @extend_schema(tags=TAG, summary="Crear un plan", request=PlanCreateSerializer, responses=PlanSerializer)
    def post(self, request):
        s = PlanCreateSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        problem = _moderation_problem(f"{s.validated_data['title']} {s.validated_data.get('description', '')} {s.validated_data['place']}")
        if problem:
            return Response({"detail": problem}, status=status.HTTP_400_BAD_REQUEST)
        with transaction.atomic():
            plan = s.save(owner=request.user)
            PlanMember.objects.create(plan=plan, user=request.user)
        add_bond(request.user, 3)
        return Response(PlanSerializer(plan, context={"request": request}).data, status=status.HTTP_201_CREATED)


class PlanDetailView(APIView):
    permission_classes = [NotGuest]

    @extend_schema(tags=TAG, summary="Detalle de un plan", responses=PlanSerializer)
    def get(self, request, plan_id):
        plan = get_object_or_404(_visible_plans(request.user), id=plan_id)
        return Response(PlanSerializer(plan, context={"request": request}).data)

    @extend_schema(tags=TAG, summary="Cancelar mi plan")
    def delete(self, request, plan_id):
        plan = get_object_or_404(Plan, id=plan_id, owner=request.user)
        plan.status = PlanStatus.CANCELLED
        plan.save(update_fields=["status"])
        return Response(status=status.HTTP_204_NO_CONTENT)


class PlanJoinView(APIView):
    permission_classes = [NotGuest]

    @extend_schema(tags=TAG, summary="Apuntarme a un plan", responses=PlanSerializer)
    def post(self, request, plan_id):
        with transaction.atomic():
            plan = get_object_or_404(_visible_plans(request.user).select_for_update(), id=plan_id)
            if plan.starts_at < timezone.now():
                return Response({"detail": "Este plan ya pasó."}, status=status.HTTP_400_BAD_REQUEST)
            if not plan.members.filter(user=request.user).exists():
                if plan.members.count() >= plan.capacity:
                    return Response({"detail": "El plan ya está lleno."}, status=status.HTTP_409_CONFLICT)
                PlanMember.objects.create(plan=plan, user=request.user)
                add_bond(request.user, 2)
        return Response(PlanSerializer(plan, context={"request": request}).data)


class PlanLeaveView(APIView):
    permission_classes = [NotGuest]

    @extend_schema(tags=TAG, summary="Salir de un plan", responses=PlanSerializer)
    def post(self, request, plan_id):
        plan = get_object_or_404(Plan, id=plan_id)
        if plan.owner_id == request.user.id:
            return Response({"detail": "Eres quien organiza: cancela el plan en vez de salir."}, status=status.HTTP_400_BAD_REQUEST)
        PlanMember.objects.filter(plan=plan, user=request.user).delete()
        return Response(PlanSerializer(plan, context={"request": request}).data)


class PlanMessagesView(APIView):
    permission_classes = [NotGuest]

    def _plan_for_member(self, request, plan_id):
        plan = get_object_or_404(Plan, id=plan_id)
        if not plan.members.filter(user=request.user).exists():
            return plan, Response({"detail": "Apúntate al plan para ver su chat."}, status=status.HTTP_403_FORBIDDEN)
        return plan, None

    @extend_schema(tags=TAG, summary="Chat grupal del plan", responses=PlanMessageSerializer(many=True))
    def get(self, request, plan_id):
        plan, error = self._plan_for_member(request, plan_id)
        if error:
            return error
        return Response(PlanMessageSerializer(plan.messages.select_related("user")[:200], many=True, context={"request": request}).data)

    @extend_schema(tags=TAG, request=PlanMessageSerializer, responses=PlanMessageSerializer)
    def post(self, request, plan_id):
        plan, error = self._plan_for_member(request, plan_id)
        if error:
            return error
        if timezone.now() > plan.starts_at + timedelta(hours=24):
            return Response({"detail": "El chat de este plan ya se cerró."}, status=status.HTTP_400_BAD_REQUEST)
        s = PlanMessageSerializer(data=request.data, context={"request": request})
        s.is_valid(raise_exception=True)
        if _BLOCKED_WORDS.search(s.validated_data["text"]):
            return Response({"detail": "Ese mensaje no está permitido."}, status=status.HTTP_400_BAD_REQUEST)
        msg = s.save(plan=plan, user=request.user)
        return Response(PlanMessageSerializer(msg, context={"request": request}).data, status=status.HTTP_201_CREATED)


class PlanReportView(APIView):
    permission_classes = [NotGuest]

    @extend_schema(tags=TAG, summary="Reportar un plan (y opcionalmente bloquear a quien lo organiza)")
    def post(self, request, plan_id):
        plan = get_object_or_404(Plan, id=plan_id)
        reason = str(request.data.get("reason", ""))[:200] or "Sin motivo"
        PlanReport.objects.get_or_create(plan=plan, reporter=request.user, defaults={"reason": reason})
        if request.data.get("block") and plan.owner_id != request.user.id:
            UserBlock.objects.get_or_create(blocker=request.user, blocked=plan.owner)
        if plan.reports.count() >= REPORTS_TO_HIDE:
            plan.status = PlanStatus.HIDDEN
            plan.save(update_fields=["status"])
        return Response(status=status.HTTP_204_NO_CONTENT)
