"""Envía los seguimientos vencidos de hoy (máximo 1 por persona y día),
respetando la hora elegida y las horas de silencio. Pensado para un cron
cada 15 minutos."""

from datetime import timedelta

from django.core.management.base import BaseCommand
from django.utils import timezone

from luna.memory import get_profile, local_today
from luna.models import DeviceToken, FollowUp, FollowUpStatus
from luna.push import send_push


def _in_quiet_hours(hour, start, end):
    return (start <= hour or hour < end) if start > end else (start <= hour < end)


class Command(BaseCommand):
    help = "Envía notificaciones de seguimiento de Luna."

    def handle(self, *args, **options):
        sent = 0
        pending = FollowUp.objects.filter(status=FollowUpStatus.PENDING).select_related("user")
        handled_users = set()
        for f in pending:
            if f.user_id in handled_users:
                continue
            profile = get_profile(f.user)
            today = local_today(profile)
            if f.due_date > today:
                continue
            from zoneinfo import ZoneInfo
            hour = timezone.now().astimezone(ZoneInfo(profile.timezone)).hour
            if hour < profile.checkin_hour or _in_quiet_hours(hour, profile.quiet_start, profile.quiet_end):
                continue
            already_today = FollowUp.objects.filter(
                user=f.user, sent_at__gte=timezone.now() - timedelta(hours=20)
            ).exists()
            if already_today:
                handled_users.add(f.user_id)
                continue
            tokens = list(DeviceToken.objects.filter(user=f.user).values_list("token", flat=True))
            send_push(tokens, "Luna", f.question, {"type": "followup", "followup_id": f.id})
            f.status = FollowUpStatus.SENT
            f.sent_at = timezone.now()
            f.save(update_fields=["status", "sent_at"])
            handled_users.add(f.user_id)
            sent += 1
        self.stdout.write(f"Seguimientos procesados: {sent}")
