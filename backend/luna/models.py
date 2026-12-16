from django.conf import settings
from django.db import models

USER = settings.AUTH_USER_MODEL


# ── Perfil de Luna (ajustes por usuario) ─────────────────────────────────────
class LunaProfile(models.Model):
    user = models.OneToOneField(USER, on_delete=models.CASCADE, related_name="luna_profile")
    learning_enabled = models.BooleanField(default=True)
    onboarding_done = models.BooleanField(default=False)
    nickname = models.CharField(max_length=60, blank=True)
    checkin_hour = models.PositiveSmallIntegerField(default=21)  # hora local (0-23)
    quiet_start = models.PositiveSmallIntegerField(default=23)
    quiet_end = models.PositiveSmallIntegerField(default=8)
    timezone = models.CharField(max_length=64, default="America/Lima")
    trusted_contact_name = models.CharField(max_length=80, blank=True)
    trusted_contact_phone = models.CharField(max_length=32, blank=True)
    bond_points = models.PositiveIntegerField(default=0)
    updated_at = models.DateTimeField(auto_now=True)

    @property
    def bond_level(self):
        return 1 + self.bond_points // 20

    def __str__(self):
        return f"LunaProfile({self.user_id})"


# ── Memoria ──────────────────────────────────────────────────────────────────
class MemoryKind(models.TextChoices):
    EVENT = "event", "Evento"
    LIKE = "like", "Gusto"
    PERSON = "person", "Persona o mascota"
    WORRY = "worry", "Preocupación"
    HABIT = "habit", "Hábito"
    FACT = "fact", "Dato"


class MemorySource(models.TextChoices):
    CHAT = "chat", "Chat"
    ONBOARDING = "onboarding", "Onboarding"
    MANUAL = "manual", "Manual"


class Memory(models.Model):
    user = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="memories")
    kind = models.CharField(max_length=10, choices=MemoryKind.choices)
    text = models.CharField(max_length=200)
    event_date = models.DateField(null=True, blank=True)
    importance = models.PositiveSmallIntegerField(default=3)
    sensitive = models.BooleanField(default=False)
    confirmed = models.BooleanField(default=True)
    source = models.CharField(max_length=12, choices=MemorySource.choices, default=MemorySource.CHAT)
    last_used_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-updated_at"]
        indexes = [models.Index(fields=["user", "kind"])]

    def __str__(self):
        return f"{self.user_id} | {self.kind}: {self.text}"


class FollowUpStatus(models.TextChoices):
    PENDING = "pending", "Pendiente"
    SENT = "sent", "Enviado"
    ANSWERED = "answered", "Respondido"
    CANCELLED = "cancelled", "Cancelado"


class FollowUp(models.Model):
    user = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="followups")
    memory = models.ForeignKey(Memory, on_delete=models.CASCADE, null=True, blank=True, related_name="followups")
    question = models.CharField(max_length=200)
    due_date = models.DateField()
    status = models.CharField(max_length=10, choices=FollowUpStatus.choices, default=FollowUpStatus.PENDING)
    answer_mood = models.PositiveSmallIntegerField(null=True, blank=True)  # 1..5
    answer_text = models.TextField(blank=True)
    sent_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["due_date"]


# ── Actividades y recomendaciones ────────────────────────────────────────────
class ContentKind(models.TextChoices):
    ACTIVITY = "activity", "Actividad"
    VIDEO = "video", "Video"
    SOUND = "sound", "Sonido"
    PLAYLIST = "playlist", "Playlist"


NEEDS = ["calm", "laugh", "distract", "sleep", "focus", "energy"]


class ContentItem(models.Model):
    slug = models.SlugField(unique=True)
    kind = models.CharField(max_length=10, choices=ContentKind.choices)
    title = models.CharField(max_length=120)
    subtitle = models.CharField(max_length=160, blank=True)
    url = models.URLField(blank=True)          # YouTube / Spotify
    asset = models.CharField(max_length=120, blank=True)  # archivo local o ruta en la app
    illustration = models.CharField(max_length=30, blank=True)  # clave de ilustración en la app
    duration_min = models.PositiveSmallIntegerField(default=5)
    needs = models.JSONField(default=list)     # p. ej. ["calm", "sleep"]
    tags = models.JSONField(default=list)      # p. ej. ["lluvia", "lo-fi"]
    is_active = models.BooleanField(default=True)
    position = models.PositiveSmallIntegerField(default=100)  # orden dentro de su necesidad
    # Sesión guiada: [{"text": "...", "seconds": 30}, ...] (la app la narra con voz)
    steps = models.JSONField(default=list, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.kind}: {self.title}"


class ActivityFeedback(models.Model):
    user = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="activity_feedback")
    item = models.ForeignKey(ContentItem, on_delete=models.SET_NULL, null=True, blank=True)
    activity = models.CharField(max_length=40)  # slug del item o tipo (breathing, sudoku…)
    # Variante dentro de la actividad (p. ej. categoría de humor de la dosis: "animales").
    variant = models.CharField(max_length=40, blank=True, default="")
    need = models.CharField(max_length=12, blank=True)
    mood_before = models.PositiveSmallIntegerField(null=True, blank=True)  # 1..5
    mood_after = models.PositiveSmallIntegerField(null=True, blank=True)
    liked = models.BooleanField(null=True, blank=True)
    hide = models.BooleanField(default=False)  # "no me recomiendes esto"
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    @property
    def helped(self):
        if self.mood_before is None or self.mood_after is None:
            return None
        return self.mood_after > self.mood_before


# ── Notificaciones y ayuda ───────────────────────────────────────────────────
class DeviceToken(models.Model):
    user = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="device_tokens")
    token = models.CharField(max_length=255, unique=True)
    platform = models.CharField(max_length=10, default="android")
    updated_at = models.DateTimeField(auto_now=True)


class HelpLine(models.Model):
    country = models.CharField(max_length=2, default="PE")
    name = models.CharField(max_length=80)
    number = models.CharField(max_length=30)
    description = models.CharField(max_length=160, blank=True)
    is_emergency = models.BooleanField(default=False)
    order = models.PositiveSmallIntegerField(default=0)
    is_active = models.BooleanField(default=True)

    class Meta:
        ordering = ["country", "order"]


# ── Planes ───────────────────────────────────────────────────────────────────
class PlanKind(models.TextChoices):
    CINE = "cine", "Cine"
    TEATRO = "teatro", "Teatro"
    ESTUDIO = "estudio", "Estudio"
    AIRE_LIBRE = "aire_libre", "Aire libre"
    COMIDA = "comida", "Comida"
    MUSICA = "musica", "Música"
    DEPORTES = "deportes", "Deportes"
    JUEGOS = "juegos", "Juegos"


class PlanStatus(models.TextChoices):
    OPEN = "open", "Abierto"
    CANCELLED = "cancelled", "Cancelado"
    HIDDEN = "hidden", "Oculto por moderación"


class Plan(models.Model):
    owner = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="plans_owned")
    kind = models.CharField(max_length=12, choices=PlanKind.choices)
    title = models.CharField(max_length=120)
    place = models.CharField(max_length=160)
    starts_at = models.DateTimeField()
    capacity = models.PositiveSmallIntegerField(default=4)
    description = models.TextField(blank=True, max_length=600)
    # Opcional. Solo lo ven quien organiza y quienes se apuntaron (por si
    # el día del plan no hay internet para usar el chat).
    contact_phone = models.CharField(max_length=20, blank=True)
    status = models.CharField(max_length=10, choices=PlanStatus.choices, default=PlanStatus.OPEN)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["starts_at"]


class PlanMember(models.Model):
    plan = models.ForeignKey(Plan, on_delete=models.CASCADE, related_name="members")
    user = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="plan_memberships")
    joined_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ("plan", "user")


class PlanMessage(models.Model):
    plan = models.ForeignKey(Plan, on_delete=models.CASCADE, related_name="messages")
    user = models.ForeignKey(USER, on_delete=models.CASCADE)
    text = models.CharField(max_length=500)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["created_at"]


class PlanReport(models.Model):
    plan = models.ForeignKey(Plan, on_delete=models.CASCADE, related_name="reports")
    reporter = models.ForeignKey(USER, on_delete=models.CASCADE)
    reason = models.CharField(max_length=200)
    reviewed = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)


class UserBlock(models.Model):
    blocker = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="blocks_made")
    blocked = models.ForeignKey(USER, on_delete=models.CASCADE, related_name="blocks_received")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ("blocker", "blocked")
