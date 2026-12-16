import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/data/datasources/luna_remote_datasource.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/domain/repositories/luna_repository.dart';

class LunaRepositoryImpl implements LunaRepository {
  final LunaRemoteDatasource _remote;
  final SharedPreferences _prefs;

  LunaRepositoryImpl(this._remote, this._prefs);

  static const _kPlansSeenAt = 'luna_plans_seen_at';

  /// Traduce errores de red/servidor a Failure. Si el backend manda un
  /// {"detail": "..."} legible (p. ej. "El plan ya está lleno"), se usa.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return const Left(NetworkOfflineFailure());
      }
      final data = e.response?.data;
      if (data is Map) {
        final detail = data['detail'];
        if (detail is String && detail.isNotEmpty)
          return Left(ServerFailure(detail));
        final first = data.values.isNotEmpty ? data.values.first : null;
        if (first is List && first.isNotEmpty)
          return Left(ServerFailure(first.first.toString()));
      }
      return Left(ServerFailure(e.message ?? 'Error del servidor'));
    } catch (e) {
      return Left(NetworkFailure('Error inesperado: $e'));
    }
  }

  Future<Either<Failure, Unit>> _unit(Future<void> Function() call) =>
      _guard(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, LunaProfileEntity>> getProfile() =>
      _guard(_remote.getProfile);

  @override
  Future<Either<Failure, LunaProfileEntity>> updateProfile(
          Map<String, dynamic> changes) =>
      _guard(() => _remote.updateProfile(changes));

  @override
  Future<Either<Failure, Unit>> saveOnboarding(OnboardingAnswers answers) =>
      _unit(() => _remote.saveOnboarding(answers));

  @override
  Future<Either<Failure, List<MemoryEntity>>> getMemories() =>
      _guard(_remote.getMemories);

  @override
  Future<Either<Failure, MemoryEntity>> updateMemory(int id, String text) =>
      _guard(() => _remote.updateMemory(id, text));

  @override
  Future<Either<Failure, MemoryEntity>> confirmMemory(int id) =>
      _guard(() => _remote.confirmMemory(id));

  @override
  Future<Either<Failure, Unit>> deleteMemory(int id) =>
      _unit(() => _remote.deleteMemory(id));

  @override
  Future<Either<Failure, Unit>> forgetAll() => _unit(_remote.forgetAll);

  @override
  Future<Either<Failure, List<FollowUpEntity>>> getTodayFollowUps() =>
      _guard(_remote.getTodayFollowUps);

  @override
  Future<Either<Failure, Unit>> answerFollowUp(
          int id, int? mood, String text) =>
      _unit(() => _remote.answerFollowUp(id, mood, text));

  @override
  Future<Either<Failure, Unit>> dismissFollowUp(int id) =>
      _unit(() => _remote.dismissFollowUp(id));

  @override
  Future<Either<Failure, List<ContentItemEntity>>> getRecommendations(
          {String? need, int limit = 3}) =>
      _guard(() => _remote.getRecommendations(need: need, limit: limit));

  @override
  Future<Either<Failure, Unit>> sendFeedback(ActivityFeedbackInput input) =>
      _unit(() => _remote.sendFeedback(input));

  @override
  Future<Either<Failure, List<WhatWorksEntity>>> getWhatWorks() =>
      _guard(_remote.getWhatWorks);

  @override
  Future<Either<Failure, List<HelpLineEntity>>> getHelpLines() =>
      _guard(_remote.getHelpLines);

  @override
  Future<Either<Failure, List<PlanEntity>>> getPlans({String? kind}) =>
      _guard(() => _remote.getPlans(kind: kind));

  @override
  Future<Either<Failure, PlanEntity>> getPlan(int id) =>
      _guard(() => _remote.getPlan(id));

  @override
  Future<Either<Failure, PlanEntity>> createPlan(NewPlan plan) =>
      _guard(() => _remote.createPlan(plan));

  @override
  Future<Either<Failure, PlanEntity>> joinPlan(int id) =>
      _guard(() => _remote.joinPlan(id));

  @override
  Future<Either<Failure, PlanEntity>> leavePlan(int id) =>
      _guard(() => _remote.leavePlan(id));

  @override
  Future<Either<Failure, Unit>> cancelPlan(int id) =>
      _unit(() => _remote.cancelPlan(id));

  @override
  Future<Either<Failure, Unit>> reportPlan(int id, String reason,
          {bool block = false}) =>
      _unit(() => _remote.reportPlan(id, reason, block: block));

  @override
  Future<Either<Failure, List<PlanMessageEntity>>> getPlanMessages(int id) =>
      _guard(() => _remote.getPlanMessages(id));

  @override
  Future<Either<Failure, PlanMessageEntity>> sendPlanMessage(
          int id, String text) =>
      _guard(() => _remote.sendPlanMessage(id, text));

  @override
  Future<Either<Failure, UpcomingFollowUps>> getUpcomingFollowUps() =>
      _guard(_remote.getUpcomingFollowUps);

  @override
  Future<Either<Failure, StoryEntity>> getStory() => _guard(_remote.getStory);

  @override
  Future<Either<Failure, List<PlanEntity>>> getNewPlansForMe() =>
      _guard(() async {
        final saved = DateTime.tryParse(_prefs.getString(_kPlansSeenAt) ?? '');
        final (plans, checkedAt) = await _remote.getNewPlansForMe(
          saved ?? DateTime.now(),
        );
        await _prefs.setString(_kPlansSeenAt, checkedAt.toIso8601String());
        return saved == null ? <PlanEntity>[] : plans;
      });
}
