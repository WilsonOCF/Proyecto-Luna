"""Notificaciones push con Firebase Cloud Messaging.

Necesita la credencial de cuenta de servicio de Firebase. Sin ella (modo
local con solo el ID del proyecto) los envíos se registran en el log y se
omiten, para que el resto del flujo se pueda probar igual."""

import logging

logger = logging.getLogger(__name__)


def send_push(tokens, title, body, data=None):
    tokens = [t for t in tokens if t]
    if not tokens:
        return 0
    try:
        from core import firebase_auth
        if firebase_auth.PROJECT_ONLY_ID:  # modo solo-ID-de-proyecto: sin credencial
            logger.info("[push omitido: sin credencial de Firebase] %s — %s (%d dispositivos)", title, body, len(tokens))
            return 0
        from firebase_admin import messaging
        message = messaging.MulticastMessage(
            tokens=tokens,
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            android=messaging.AndroidConfig(priority="normal"),
        )
        response = messaging.send_each_for_multicast(message)
        return response.success_count
    except Exception as exc:
        logger.warning("Push failed: %s", exc)
        return 0
