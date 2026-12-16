from django.utils import timezone
from rest_framework import serializers

from .models import (
    ActivityFeedback, ContentItem, FollowUp, HelpLine, LunaProfile, Memory, MemoryKind,
    NEEDS, Plan, PlanKind, PlanMessage,
)


class MemorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Memory
        fields = ("id", "kind", "text", "event_date", "importance", "sensitive", "confirmed", "source", "created_at", "updated_at")
        read_only_fields = ("id", "sensitive", "confirmed", "source", "created_at", "updated_at")

    def validate_text(self, value):
        value = value.strip()
        if len(value) < 3:
            raise serializers.ValidationError("Escribe al menos 3 caracteres.")
        return value


class MemoryCreateSerializer(MemorySerializer):
    kind = serializers.ChoiceField(choices=MemoryKind.choices, default=MemoryKind.FACT)


class LunaProfileSerializer(serializers.ModelSerializer):
    bond_level = serializers.IntegerField(read_only=True)
    memories_count = serializers.SerializerMethodField()

    class Meta:
        model = LunaProfile
        fields = (
            "learning_enabled", "onboarding_done", "nickname", "checkin_hour", "quiet_start", "quiet_end",
            "timezone", "trusted_contact_name", "trusted_contact_phone", "bond_points", "bond_level",
            "memories_count",
        )
        read_only_fields = ("onboarding_done", "bond_points", "bond_level", "memories_count")

    def get_memories_count(self, obj):
        return Memory.objects.filter(user=obj.user).count()

    def validate(self, attrs):
        for f in ("checkin_hour", "quiet_start", "quiet_end"):
            if f in attrs and not 0 <= attrs[f] <= 23:
                raise serializers.ValidationError({f: "Debe estar entre 0 y 23."})
        return attrs


class OnboardingSerializer(serializers.Serializer):
    nickname = serializers.CharField(max_length=60, required=False, allow_blank=True)
    stressors = serializers.ListField(child=serializers.CharField(max_length=40), max_length=8, required=False, default=list)
    likes = serializers.ListField(child=serializers.CharField(max_length=40), max_length=10, required=False, default=list)
    checkin_hour = serializers.IntegerField(min_value=0, max_value=23, required=False, allow_null=True)


class FollowUpSerializer(serializers.ModelSerializer):
    memory_text = serializers.CharField(source="memory.text", default="", read_only=True)

    class Meta:
        model = FollowUp
        fields = ("id", "question", "due_date", "status", "memory_text")


class FollowUpAnswerSerializer(serializers.Serializer):
    mood = serializers.IntegerField(min_value=1, max_value=5, required=False, allow_null=True)
    text = serializers.CharField(max_length=1000, required=False, allow_blank=True, default="")


class ContentItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = ContentItem
        fields = ("slug", "kind", "title", "subtitle", "url", "asset", "illustration", "duration_min", "needs", "tags", "position", "steps")


class ActivityFeedbackSerializer(serializers.ModelSerializer):
    need = serializers.ChoiceField(choices=[(n, n) for n in NEEDS], required=False, allow_blank=True)
    mood_before = serializers.IntegerField(min_value=1, max_value=5, required=False, allow_null=True)
    mood_after = serializers.IntegerField(min_value=1, max_value=5, required=False, allow_null=True)

    class Meta:
        model = ActivityFeedback
        fields = ("id", "activity", "variant", "need", "mood_before", "mood_after", "liked", "hide", "created_at")
        read_only_fields = ("id", "created_at")


class HelpLineSerializer(serializers.ModelSerializer):
    class Meta:
        model = HelpLine
        fields = ("name", "number", "description", "is_emergency")


class DeviceTokenSerializer(serializers.Serializer):
    token = serializers.CharField(max_length=255)
    platform = serializers.ChoiceField(choices=[("android", "android"), ("ios", "ios"), ("web", "web")], default="android")


def public_name(user):
    profile = getattr(user, "luna_profile", None)
    if profile and profile.nickname:
        return profile.nickname
    if user.full_name:
        return user.full_name.split()[0]
    return (user.email or "Alguien").split("@")[0][:12]


class PlanSerializer(serializers.ModelSerializer):
    owner_name = serializers.SerializerMethodField()
    members_count = serializers.SerializerMethodField()
    member_names = serializers.SerializerMethodField()
    is_member = serializers.SerializerMethodField()
    is_owner = serializers.SerializerMethodField()
    contact_phone = serializers.SerializerMethodField()
    has_contact_phone = serializers.SerializerMethodField()

    class Meta:
        model = Plan
        fields = (
            "id", "kind", "title", "place", "starts_at", "capacity", "description", "status",
            "owner_name", "members_count", "member_names", "is_member", "is_owner", "created_at",
            "contact_phone", "has_contact_phone",
        )
        read_only_fields = ("id", "status", "created_at")

    def _uid(self):
        return self.context["request"].user.id

    def get_owner_name(self, obj):
        return public_name(obj.owner)

    def get_members_count(self, obj):
        return obj.members.count()

    def get_member_names(self, obj):
        return [public_name(m.user) for m in obj.members.select_related("user")[:6]]

    def get_is_member(self, obj):
        return obj.members.filter(user_id=self._uid()).exists()

    def get_is_owner(self, obj):
        return obj.owner_id == self._uid()

    def get_has_contact_phone(self, obj):
        return bool(obj.contact_phone)

    def get_contact_phone(self, obj):
        # Privacidad: el número solo se entrega a quien organiza o se apuntó.
        if self.get_is_owner(obj) or self.get_is_member(obj):
            return obj.contact_phone
        return ""


class PlanCreateSerializer(serializers.ModelSerializer):
    kind = serializers.ChoiceField(choices=PlanKind.choices)
    capacity = serializers.IntegerField(min_value=2, max_value=12, default=4)
    public_place_ack = serializers.BooleanField(write_only=True)

    class Meta:
        model = Plan
        fields = ("kind", "title", "place", "starts_at", "capacity", "description", "contact_phone", "public_place_ack")
        extra_kwargs = {"contact_phone": {"required": False, "allow_blank": True}}

    def validate_contact_phone(self, value):
        value = (value or "").strip()
        if not value:
            return ""
        import re
        digits = re.sub(r"\D", "", value)
        if not re.fullmatch(r"\+?[\d\s-]+", value) or not 6 <= len(digits) <= 15:
            raise serializers.ValidationError("Escribe un número válido, p. ej. 987 654 321.")
        return value

    def validate_starts_at(self, value):
        if value < timezone.now():
            raise serializers.ValidationError("La fecha del plan debe ser futura.")
        return value

    def validate_public_place_ack(self, value):
        if not value:
            raise serializers.ValidationError("Debes confirmar que el plan es en un lugar público.")
        return value

    def create(self, validated_data):
        validated_data.pop("public_place_ack", None)
        return super().create(validated_data)


class PlanMessageSerializer(serializers.ModelSerializer):
    author = serializers.SerializerMethodField()
    is_mine = serializers.SerializerMethodField()

    class Meta:
        model = PlanMessage
        fields = ("id", "text", "author", "is_mine", "created_at")
        read_only_fields = ("id", "author", "is_mine", "created_at")

    def get_author(self, obj):
        return public_name(obj.user)

    def get_is_mine(self, obj):
        return obj.user_id == self.context["request"].user.id
