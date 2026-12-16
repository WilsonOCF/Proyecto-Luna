import 'package:dartz/dartz.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';

abstract class LunaRepository {
  Future<Either<Failure, LunaProfileEntity>> getProfile();
  Future<Either<Failure, LunaProfileEntity>> updateProfile(
      Map<String, dynamic> changes);
  Future<Either<Failure, Unit>> saveOnboarding(OnboardingAnswers answers);

  Future<Either<Failure, List<MemoryEntity>>> getMemories();
  Future<Either<Failure, MemoryEntity>> updateMemory(int id, String text);
  Future<Either<Failure, MemoryEntity>> confirmMemory(int id);
  Future<Either<Failure, Unit>> deleteMemory(int id);
  Future<Either<Failure, Unit>> forgetAll();

  Future<Either<Failure, List<FollowUpEntity>>> getTodayFollowUps();
  Future<Either<Failure, Unit>> answerFollowUp(int id, int? mood, String text);
  Future<Either<Failure, Unit>> dismissFollowUp(int id);
  Future<Either<Failure, UpcomingFollowUps>> getUpcomingFollowUps();
  Future<Either<Failure, StoryEntity>> getStory();

  Future<Either<Failure, List<ContentItemEntity>>> getRecommendations(
      {String? need, int limit = 3});
  Future<Either<Failure, Unit>> sendFeedback(ActivityFeedbackInput input);
  Future<Either<Failure, List<WhatWorksEntity>>> getWhatWorks();

  Future<Either<Failure, List<HelpLineEntity>>> getHelpLines();

  Future<Either<Failure, List<PlanEntity>>> getPlans({String? kind});
  Future<Either<Failure, PlanEntity>> getPlan(int id);

  /// Planes nuevos desde la última revisión que coinciden con tus gustos.
  /// La primera vez solo marca el punto de partida (no avisa de planes viejos).
  Future<Either<Failure, List<PlanEntity>>> getNewPlansForMe();
  Future<Either<Failure, PlanEntity>> createPlan(NewPlan plan);
  Future<Either<Failure, PlanEntity>> joinPlan(int id);
  Future<Either<Failure, PlanEntity>> leavePlan(int id);
  Future<Either<Failure, Unit>> cancelPlan(int id);
  Future<Either<Failure, Unit>> reportPlan(int id, String reason,
      {bool block = false});
  Future<Either<Failure, List<PlanMessageEntity>>> getPlanMessages(int id);
  Future<Either<Failure, PlanMessageEntity>> sendPlanMessage(
      int id, String text);
}
