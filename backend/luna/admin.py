from django.contrib import admin

from .models import (
    ActivityFeedback, ContentItem, DeviceToken, FollowUp, HelpLine, LunaProfile, Memory, Plan,
    PlanMember, PlanMessage, PlanReport, UserBlock,
)


@admin.register(Memory)
class MemoryAdmin(admin.ModelAdmin):
    list_display = ("user", "kind", "text", "event_date", "confirmed", "source", "updated_at")
    list_filter = ("kind", "confirmed", "source")
    search_fields = ("text", "user__email")


@admin.register(FollowUp)
class FollowUpAdmin(admin.ModelAdmin):
    list_display = ("user", "question", "due_date", "status")
    list_filter = ("status",)


@admin.register(ContentItem)
class ContentItemAdmin(admin.ModelAdmin):
    list_display = ("title", "kind", "duration_min", "is_active")
    list_filter = ("kind", "is_active")
    search_fields = ("title", "slug")


@admin.register(Plan)
class PlanAdmin(admin.ModelAdmin):
    list_display = ("title", "kind", "owner", "starts_at", "status")
    list_filter = ("status", "kind")


@admin.register(PlanReport)
class PlanReportAdmin(admin.ModelAdmin):
    list_display = ("plan", "reporter", "reason", "reviewed", "created_at")
    list_filter = ("reviewed",)


for model in (LunaProfile, ActivityFeedback, DeviceToken, HelpLine, PlanMember, PlanMessage, UserBlock):
    admin.site.register(model)
