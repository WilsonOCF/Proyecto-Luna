import 'package:lueur/features/luna/domain/entities/luna_entities.dart';

/// Conversión JSON ⇄ entidades para la API /api/v1/luna/.
class LunaModels {
  const LunaModels._();

  static String _s(Object? v) => v?.toString() ?? '';
  static int _i(Object? v, [int fallback = 0]) =>
      v is int ? v : int.tryParse(_s(v)) ?? fallback;
  static DateTime? _d(Object? v) => v == null ? null : DateTime.tryParse(_s(v));

  static MemoryEntity memory(Map<String, dynamic> j) => MemoryEntity(
        id: _i(j['id']),
        kind: memoryKindFrom(_s(j['kind'])),
        text: _s(j['text']),
        eventDate: _d(j['event_date']),
        confirmed: j['confirmed'] as bool? ?? true,
        sensitive: j['sensitive'] as bool? ?? false,
        source: _s(j['source']),
      );

  static FollowUpEntity followUp(Map<String, dynamic> j) => FollowUpEntity(
        id: _i(j['id']),
        question: _s(j['question']),
        memoryText: _s(j['memory_text']),
      );

  static ContentItemEntity contentItem(Map<String, dynamic> j) =>
      ContentItemEntity(
        slug: _s(j['slug']),
        kind: _s(j['kind']),
        title: _s(j['title']),
        subtitle: _s(j['subtitle']),
        url: _s(j['url']),
        asset: _s(j['asset']),
        illustration: _s(j['illustration']),
        durationMin: _i(j['duration_min'], 5),
        needs: (j['needs'] as List<dynamic>? ?? const []).map(_s).toList(),
        why: _s(j['why']),
        steps: (j['steps'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
      );

  static StoryEntity story(Map<String, dynamic> j) => StoryEntity(
        title: _s(j['title']),
        paragraphs:
            (j['paragraphs'] as List<dynamic>? ?? const []).map(_s).toList(),
      );

  static UpcomingFollowUps upcoming(Map<String, dynamic> j) =>
      UpcomingFollowUps(
        checkinHour: _i(j['checkin_hour'], 21),
        items: (j['followups'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((f) => (followUp(f), _d(f['due_date']) ?? DateTime.now()))
            .toList(),
      );

  static WhatWorksEntity whatWorks(Map<String, dynamic> j) => WhatWorksEntity(
        activity: _s(j['activity']),
        title: _s(j['title']),
        helped: _i(j['helped']),
        total: _i(j['total']),
        rate: (j['rate'] as num?)?.toDouble() ?? 0,
      );

  static LunaProfileEntity profile(Map<String, dynamic> j) => LunaProfileEntity(
        learningEnabled: j['learning_enabled'] as bool? ?? true,
        onboardingDone: j['onboarding_done'] as bool? ?? false,
        nickname: _s(j['nickname']),
        checkinHour: _i(j['checkin_hour'], 21),
        quietStart: _i(j['quiet_start'], 23),
        quietEnd: _i(j['quiet_end'], 8),
        trustedContactName: _s(j['trusted_contact_name']),
        trustedContactPhone: _s(j['trusted_contact_phone']),
        bondPoints: _i(j['bond_points']),
        bondLevel: _i(j['bond_level'], 1),
        memoriesCount: _i(j['memories_count']),
      );

  static HelpLineEntity helpLine(Map<String, dynamic> j) => HelpLineEntity(
        name: _s(j['name']),
        number: _s(j['number']),
        description: _s(j['description']),
        isEmergency: j['is_emergency'] as bool? ?? false,
      );

  static PlanEntity plan(Map<String, dynamic> j) => PlanEntity(
        id: _i(j['id']),
        kind: planKindFrom(_s(j['kind'])),
        title: _s(j['title']),
        place: _s(j['place']),
        startsAt: _d(j['starts_at'])?.toLocal() ?? DateTime.now(),
        capacity: _i(j['capacity'], 4),
        description: _s(j['description']),
        ownerName: _s(j['owner_name']),
        membersCount: _i(j['members_count']),
        memberNames:
            (j['member_names'] as List<dynamic>? ?? const []).map(_s).toList(),
        isMember: j['is_member'] as bool? ?? false,
        isOwner: j['is_owner'] as bool? ?? false,
        contactPhone: _s(j['contact_phone']),
        hasContactPhone: j['has_contact_phone'] as bool? ?? false,
        reason: _s(j['reason']),
      );

  static PlanMessageEntity planMessage(Map<String, dynamic> j) =>
      PlanMessageEntity(
        id: _i(j['id']),
        text: _s(j['text']),
        author: _s(j['author']),
        isMine: j['is_mine'] as bool? ?? false,
        createdAt: _d(j['created_at'])?.toLocal() ?? DateTime.now(),
      );

  static Map<String, dynamic> newPlan(NewPlan p) => {
        'kind': p.kind.name,
        'title': p.title,
        'place': p.place,
        'starts_at': p.startsAt.toUtc().toIso8601String(),
        'capacity': p.capacity,
        'description': p.description,
        if (p.contactPhone.isNotEmpty) 'contact_phone': p.contactPhone,
        'public_place_ack': true,
      };

  static Map<String, dynamic> onboarding(OnboardingAnswers a) => {
        'nickname': a.nickname,
        'stressors': a.stressors,
        'likes': a.likes,
        if (a.checkinHour != null) 'checkin_hour': a.checkinHour,
      };

  static Map<String, dynamic> feedback(ActivityFeedbackInput f) => {
        'activity': f.activity,
        if (f.variant.isNotEmpty) 'variant': f.variant,
        if (f.need.isNotEmpty) 'need': f.need,
        if (f.moodBefore != null) 'mood_before': f.moodBefore,
        if (f.moodAfter != null) 'mood_after': f.moodAfter,
        if (f.liked != null) 'liked': f.liked,
        'hide': f.hide,
      };
}
