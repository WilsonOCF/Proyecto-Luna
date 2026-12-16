"""
Modo invitado (sin cuenta de Firebase).

El proyecto de Firebase no permite cuentas anónimas, así que el backend crea
un usuario invitado y le entrega un token firmado ("Authorization: Guest <token>").
Con él se prueba la app (Luna, actividades, diario); Planes pide cuenta real.
"""

import uuid

from drf_spectacular.extensions import OpenApiAuthenticationExtension
from drf_spectacular.utils import extend_schema
from rest_framework import status
from rest_framework.permissions import AllowAny, BasePermission
from rest_framework.response import Response
from rest_framework.throttling import AnonRateThrottle
from rest_framework.views import APIView

from accounts.models import User  # noqa: E402

from core.guest_token_auth import (  # noqa: F401
    GUEST_DOMAIN, is_guest, make_guest_token, user_from_guest_token,
)


class NotGuest(BasePermission):
    """Planes es para personas con cuenta: así hay una identidad real detrás."""

    message = "Crea una cuenta para ver planes y apuntarte con otras personas."

    def has_permission(self, request, view):
        return bool(request.user and request.user.is_authenticated and not is_guest(request.user))


class GuestSessionThrottle(AnonRateThrottle):
    rate = "30/hour"


class GuestSessionView(APIView):
    """Crea (o reutiliza) un invitado. Body opcional: {"guest_token": "..."}."""

    authentication_classes = []
    permission_classes = [AllowAny]
    throttle_classes = [GuestSessionThrottle]

    @extend_schema(tags=["Accounts"], summary="Sesión de invitado (sin cuenta)")
    def post(self, request):
        existing = request.data.get("guest_token") if isinstance(request.data, dict) else None
        user = user_from_guest_token(existing) if existing else None
        created = False
        if user is None:
            uid = uuid.uuid4().hex[:16]
            user = User.objects.create(email=f"guest-{uid}@{GUEST_DOMAIN}", username=f"guest-{uid}",
                                       full_name="Invitado", preferred_language="es")
            user.set_unusable_password()
            user.save()
            created = True
        return Response(
            {"guest_token": make_guest_token(user), "user_id": user.id, "is_new_user": created},
            status=status.HTTP_201_CREATED if created else status.HTTP_200_OK,
        )
