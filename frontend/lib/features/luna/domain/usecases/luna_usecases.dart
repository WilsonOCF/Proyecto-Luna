import 'package:dartz/dartz.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/domain/repositories/luna_repository.dart';

// Casos de uso de Luna. Son finos a propósito: la lógica de negocio vive en
// el backend (selección de recuerdos, recomendaciones, moderación).

// ── Perfil ──
class GetLunaProfileUseCase {
  final LunaRepository _repo;
  GetLunaProfileUseCase(this._repo);
  Future<Either<Failure, LunaProfileEntity>> call() => _repo.getProfile();
}

class UpdateLunaProfileUseCase {
  final LunaRepository _repo;
  UpdateLunaProfileUseCase(this._repo);
  Future<Either<Failure, LunaProfileEntity>> call(
          Map<String, dynamic> changes) =>
      _repo.updateProfile(changes);
}

class SaveOnboardingUseCase {
  final LunaRepository _repo;
  SaveOnboardingUseCase(this._repo);
  Future<Either<Failure, Unit>> call(OnboardingAnswers answers) =>
      _repo.saveOnboarding(answers);
}

// ── Memoria ──
class GetMemoriesUseCase {
  final LunaRepository _repo;
  GetMemoriesUseCase(this._repo);
  Future<Either<Failure, List<MemoryEntity>>> call() => _repo.getMemories();
}

class UpdateMemoryUseCase {
  final LunaRepository _repo;
  UpdateMemoryUseCase(this._repo);
  Future<Either<Failure, MemoryEntity>> call(int id, String text) =>
      _repo.updateMemory(id, text);
}

class ConfirmMemoryUseCase {
  final LunaRepository _repo;
  ConfirmMemoryUseCase(this._repo);
  Future<Either<Failure, MemoryEntity>> call(int id) => _repo.confirmMemory(id);
}

class DeleteMemoryUseCase {
  final LunaRepository _repo;
  DeleteMemoryUseCase(this._repo);
  Future<Either<Failure, Unit>> call(int id) => _repo.deleteMemory(id);
}

class ForgetAllMemoriesUseCase {
  final LunaRepository _repo;
  ForgetAllMemoriesUseCase(this._repo);
  Future<Either<Failure, Unit>> call() => _repo.forgetAll();
}

// ── Seguimientos ──
class GetTodayFollowUpsUseCase {
  final LunaRepository _repo;
  GetTodayFollowUpsUseCase(this._repo);
  Future<Either<Failure, List<FollowUpEntity>>> call() =>
      _repo.getTodayFollowUps();
}

class AnswerFollowUpUseCase {
  final LunaRepository _repo;
  AnswerFollowUpUseCase(this._repo);
  Future<Either<Failure, Unit>> call(int id, {int? mood, String text = ''}) =>
      _repo.answerFollowUp(id, mood, text);
}

class DismissFollowUpUseCase {
  final LunaRepository _repo;
  DismissFollowUpUseCase(this._repo);
  Future<Either<Failure, Unit>> call(int id) => _repo.dismissFollowUp(id);
}

// ── Actividades ──
class GetRecommendationsUseCase {
  final LunaRepository _repo;
  GetRecommendationsUseCase(this._repo);
  Future<Either<Failure, List<ContentItemEntity>>> call(
          {LunaNeed? need, int limit = 3}) =>
      _repo.getRecommendations(need: need?.name, limit: limit);
}

class SendActivityFeedbackUseCase {
  final LunaRepository _repo;
  SendActivityFeedbackUseCase(this._repo);
  Future<Either<Failure, Unit>> call(ActivityFeedbackInput input) =>
      _repo.sendFeedback(input);
}

class GetWhatWorksUseCase {
  final LunaRepository _repo;
  GetWhatWorksUseCase(this._repo);
  Future<Either<Failure, List<WhatWorksEntity>>> call() => _repo.getWhatWorks();
}

// ── Ayuda ──
class GetHelpLinesUseCase {
  final LunaRepository _repo;
  GetHelpLinesUseCase(this._repo);
  Future<Either<Failure, List<HelpLineEntity>>> call() => _repo.getHelpLines();
}

// ── Planes ──
class GetPlansUseCase {
  final LunaRepository _repo;
  GetPlansUseCase(this._repo);
  Future<Either<Failure, List<PlanEntity>>> call({PlanKind? kind}) =>
      _repo.getPlans(kind: kind?.name);
}

class GetPlanUseCase {
  final LunaRepository _repo;
  GetPlanUseCase(this._repo);
  Future<Either<Failure, PlanEntity>> call(int id) => _repo.getPlan(id);
}

class CreatePlanUseCase {
  final LunaRepository _repo;
  CreatePlanUseCase(this._repo);
  Future<Either<Failure, PlanEntity>> call(NewPlan plan) =>
      _repo.createPlan(plan);
}

class JoinPlanUseCase {
  final LunaRepository _repo;
  JoinPlanUseCase(this._repo);
  Future<Either<Failure, PlanEntity>> call(int id) => _repo.joinPlan(id);
}

class LeavePlanUseCase {
  final LunaRepository _repo;
  LeavePlanUseCase(this._repo);
  Future<Either<Failure, PlanEntity>> call(int id) => _repo.leavePlan(id);
}

class CancelPlanUseCase {
  final LunaRepository _repo;
  CancelPlanUseCase(this._repo);
  Future<Either<Failure, Unit>> call(int id) => _repo.cancelPlan(id);
}

class ReportPlanUseCase {
  final LunaRepository _repo;
  ReportPlanUseCase(this._repo);
  Future<Either<Failure, Unit>> call(int id, String reason,
          {bool block = false}) =>
      _repo.reportPlan(id, reason, block: block);
}

class GetPlanMessagesUseCase {
  final LunaRepository _repo;
  GetPlanMessagesUseCase(this._repo);
  Future<Either<Failure, List<PlanMessageEntity>>> call(int id) =>
      _repo.getPlanMessages(id);
}

class SendPlanMessageUseCase {
  final LunaRepository _repo;
  SendPlanMessageUseCase(this._repo);
  Future<Either<Failure, PlanMessageEntity>> call(int id, String text) =>
      _repo.sendPlanMessage(id, text);
}

class GetUpcomingFollowUpsUseCase {
  final LunaRepository _repo;
  GetUpcomingFollowUpsUseCase(this._repo);
  Future<Either<Failure, UpcomingFollowUps>> call() =>
      _repo.getUpcomingFollowUps();
}

class GetStoryUseCase {
  final LunaRepository _repo;
  GetStoryUseCase(this._repo);
  Future<Either<Failure, StoryEntity>> call() => _repo.getStory();
}

class GetNewPlansForMeUseCase {
  final LunaRepository _repo;
  GetNewPlansForMeUseCase(this._repo);
  Future<Either<Failure, List<PlanEntity>>> call() => _repo.getNewPlansForMe();
}
