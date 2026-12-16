import 'package:dio/dio.dart';
import 'package:lueur/features/luna/data/models/luna_models.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';

/// Cliente de la API /api/v1/luna/ (memoria, seguimientos, actividades,
/// planes, ayuda). Lanza DioException; el repositorio las traduce a Failure.
class LunaRemoteDatasource {
  final Dio _dio;

  LunaRemoteDatasource(this._dio);

  static const _base = '/api/v1/luna';

  List<T> _list<T>(Object? data, T Function(Map<String, dynamic>) parse) =>
      (data as List<dynamic>? ?? const [])
          .map((e) => parse(e as Map<String, dynamic>))
          .toList();

  // Perfil
  Future<LunaProfileEntity> getProfile() async => LunaModels.profile(
      (await _dio.get('$_base/profile/')).data as Map<String, dynamic>);

  Future<LunaProfileEntity> updateProfile(Map<String, dynamic> changes) async =>
      LunaModels.profile((await _dio.patch('$_base/profile/', data: changes))
          .data as Map<String, dynamic>);

  Future<void> saveOnboarding(OnboardingAnswers answers) =>
      _dio.post('$_base/onboarding/', data: LunaModels.onboarding(answers));

  // Memoria
  Future<List<MemoryEntity>> getMemories() async =>
      _list((await _dio.get('$_base/memory/')).data, LunaModels.memory);

  Future<MemoryEntity> updateMemory(
          int id, String text) async =>
      LunaModels.memory(
          (await _dio.patch('$_base/memory/$id/', data: {'text': text})).data
              as Map<String, dynamic>);

  Future<MemoryEntity> confirmMemory(int id) async =>
      LunaModels.memory((await _dio.post('$_base/memory/$id/confirm/')).data
          as Map<String, dynamic>);

  Future<void> deleteMemory(int id) => _dio.delete('$_base/memory/$id/');

  Future<void> forgetAll() => _dio.delete('$_base/memory/');

  // Seguimientos
  Future<List<FollowUpEntity>> getTodayFollowUps() async => _list(
      (await _dio.get('$_base/followups/today/')).data, LunaModels.followUp);

  Future<void> answerFollowUp(int id, int? mood, String text) => _dio
      .post('$_base/followups/$id/answer/', data: {'mood': mood, 'text': text});

  Future<void> dismissFollowUp(int id) =>
      _dio.post('$_base/followups/$id/dismiss/');

  Future<UpcomingFollowUps> getUpcomingFollowUps() async => LunaModels.upcoming(
        (await _dio.get('$_base/followups/upcoming/')).data
            as Map<String, dynamic>,
      );

  Future<StoryEntity> getStory() async => LunaModels.story(
      (await _dio.post('$_base/story/')).data as Map<String, dynamic>);

  // Actividades
  Future<List<ContentItemEntity>> getRecommendations(
          {String? need, int limit = 3}) async =>
      _list(
        (await _dio.get(
          '$_base/recommendations/',
          queryParameters: {
            if (need != null) 'need': need,
            'limit': limit,
          },
        ))
            .data,
        LunaModels.contentItem,
      );

  Future<List<ContentItemEntity>> getContent({String? need}) async => _list(
        (await _dio.get('$_base/content/',
                queryParameters: {if (need != null) 'need': need}))
            .data,
        LunaModels.contentItem,
      );

  Future<void> sendFeedback(ActivityFeedbackInput input) =>
      _dio.post('$_base/activity-feedback/', data: LunaModels.feedback(input));

  Future<List<WhatWorksEntity>> getWhatWorks() async => _list(
      (await _dio.get('$_base/insights/what-works/')).data,
      LunaModels.whatWorks);

  // Ayuda
  Future<List<HelpLineEntity>> getHelpLines({String country = 'PE'}) async =>
      _list(
        (await _dio.get('$_base/help-lines/',
                queryParameters: {'country': country}))
            .data,
        LunaModels.helpLine,
      );

  // Planes
  Future<List<PlanEntity>> getPlans({String? kind}) async => _list(
        (await _dio.get('$_base/plans/',
                queryParameters: {if (kind != null) 'kind': kind}))
            .data,
        LunaModels.plan,
      );

  /// Planes nuevos desde [since] que coinciden con tus gustos.
  Future<(List<PlanEntity>, DateTime)> getNewPlansForMe(DateTime since) async {
    final data = (await _dio.get(
      '$_base/plans/new-for-me/',
      queryParameters: {'since': since.toUtc().toIso8601String()},
    ))
        .data as Map<String, dynamic>;
    return (
      _list(data['plans'], LunaModels.plan),
      DateTime.tryParse(data['checked_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Future<PlanEntity> getPlan(int id) async => LunaModels.plan(
      (await _dio.get('$_base/plans/$id/')).data as Map<String, dynamic>);

  Future<PlanEntity> createPlan(NewPlan plan) async => LunaModels.plan(
      (await _dio.post('$_base/plans/', data: LunaModels.newPlan(plan))).data
          as Map<String, dynamic>);

  Future<PlanEntity> joinPlan(int id) async => LunaModels.plan(
      (await _dio.post('$_base/plans/$id/join/')).data as Map<String, dynamic>);

  Future<PlanEntity> leavePlan(int id) async =>
      LunaModels.plan((await _dio.post('$_base/plans/$id/leave/')).data
          as Map<String, dynamic>);

  Future<void> cancelPlan(int id) => _dio.delete('$_base/plans/$id/');

  Future<void> reportPlan(int id, String reason, {bool block = false}) =>
      _dio.post('$_base/plans/$id/report/',
          data: {'reason': reason, 'block': block});

  Future<List<PlanMessageEntity>> getPlanMessages(int id) async => _list(
      (await _dio.get('$_base/plans/$id/messages/')).data,
      LunaModels.planMessage);

  Future<PlanMessageEntity> sendPlanMessage(int id, String text) async =>
      LunaModels.planMessage(
        (await _dio.post('$_base/plans/$id/messages/', data: {'text': text}))
            .data as Map<String, dynamic>,
      );
}
