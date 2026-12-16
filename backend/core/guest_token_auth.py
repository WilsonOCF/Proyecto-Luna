"""Autenticación "Authorization: Guest <token>" (sin importar vistas: evita
imports circulares al cargar DEFAULT_AUTHENTICATION_CLASSES)."""

from django.core import signing
from drf_spectacular.extensions import OpenApiAuthenticationExtension
from rest_framework.authentication import BaseAuthentication
from rest_framework.exceptions import AuthenticationFailed

GUEST_DOMAIN = "guest.luna.local"
_SALT = "luna-guest-session"
_KEYWORD = "Guest"


def is_guest(user) -> bool:
    return bool(getattr(user, "is_authenticated", False)) and (user.email or "").endswith("@" + GUEST_DOMAIN)


def make_guest_token(user) -> str:
    return signing.dumps({"uid": user.id}, salt=_SALT)


def user_from_guest_token(token):
    from accounts.models import User

    try:
        data = signing.loads(token, salt=_SALT)
    except signing.BadSignature:
        return None
    user = User.objects.filter(id=data.get("uid")).first()
    return user if user and is_guest(user) else None


class GuestTokenAuthentication(BaseAuthentication):
    def authenticate(self, request):
        header = request.META.get("HTTP_AUTHORIZATION", "")
        if not header.startswith(f"{_KEYWORD} "):
            return None
        user = user_from_guest_token(header[len(_KEYWORD) + 1:].strip())
        if user is None:
            raise AuthenticationFailed("Sesión de invitado inválida.")
        return (user, None)

    def authenticate_header(self, request):
        return _KEYWORD


class GuestTokenScheme(OpenApiAuthenticationExtension):
    target_class = "core.guest_auth.GuestTokenAuthentication"
    name = "GuestToken"

    def get_security_definition(self, auto_schema):
        return {"type": "apiKey", "in": "header", "name": "Authorization", "description": "Guest <token>"}




class GuestTokenScheme(OpenApiAuthenticationExtension):
    target_class = "core.guest_token_auth.GuestTokenAuthentication"
    name = "GuestToken"

    def get_security_definition(self, auto_schema):
        return {"type": "apiKey", "in": "header", "name": "Authorization", "description": "Guest <token>"}
