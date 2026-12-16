from django.urls import path

from . import views as v

urlpatterns = [
    path("profile/", v.ProfileView.as_view()),
    path("onboarding/", v.OnboardingView.as_view()),
    path("memory/", v.MemoryListView.as_view()),
    path("memory/<int:memory_id>/", v.MemoryDetailView.as_view()),
    path("memory/<int:memory_id>/confirm/", v.MemoryConfirmView.as_view()),
    path("followups/today/", v.FollowUpTodayView.as_view()),
    path("followups/upcoming/", v.FollowUpUpcomingView.as_view()),
    path("followups/<int:followup_id>/answer/", v.FollowUpAnswerView.as_view()),
    path("story/", v.StoryView.as_view()),
    path("followups/<int:followup_id>/dismiss/", v.FollowUpDismissView.as_view()),
    path("content/", v.ContentListView.as_view()),
    path("recommendations/", v.RecommendationsView.as_view()),
    path("activity-feedback/", v.ActivityFeedbackView.as_view()),
    path("insights/what-works/", v.WhatWorksView.as_view()),
    path("devices/", v.DeviceTokenView.as_view()),
    path("help-lines/", v.HelpLinesView.as_view()),
    path("plans/", v.PlanListView.as_view()),
    path("plans/new-for-me/", v.PlanNewForMeView.as_view()),
    path("plans/<int:plan_id>/", v.PlanDetailView.as_view()),
    path("plans/<int:plan_id>/join/", v.PlanJoinView.as_view()),
    path("plans/<int:plan_id>/leave/", v.PlanLeaveView.as_view()),
    path("plans/<int:plan_id>/messages/", v.PlanMessagesView.as_view()),
    path("plans/<int:plan_id>/report/", v.PlanReportView.as_view()),
]
