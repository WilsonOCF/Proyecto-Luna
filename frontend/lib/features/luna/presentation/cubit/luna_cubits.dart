import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/errors/failures.dart';
import 'package:lueur/core/notifications/reminder_service.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/domain/usecases/luna_usecases.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';

// ─────────────────────────── Inicio ───────────────────────────
class LunaHomeData extends Equatable {
  final LunaProfileEntity profile;
  final List<FollowUpEntity> followUps;
  final List<ContentItemEntity> suggestions;
  final PlanEntity? planForYou;

  const LunaHomeData({
    required this.profile,
    this.followUps = const [],
    this.suggestions = const [],
    this.planForYou,
  });

  LunaHomeData copyWith({List<FollowUpEntity>? followUps}) => LunaHomeData(
        profile: profile,
        followUps: followUps ?? this.followUps,
        suggestions: suggestions,
        planForYou: planForYou,
      );

  @override
  List<Object?> get props => [profile, followUps, suggestions, planForYou];
}

class LunaHomeCubit extends Cubit<LunaLoad<LunaHomeData>> {
  final GetLunaProfileUseCase _getProfile;
  final GetTodayFollowUpsUseCase _getFollowUps;
  final GetRecommendationsUseCase _getRecommendations;
  final AnswerFollowUpUseCase _answer;
  final DismissFollowUpUseCase _dismiss;
  final GetPlansUseCase _getPlans;
  final GetUpcomingFollowUpsUseCase _getUpcoming;
  final ReminderService _reminders;
  final GetNewPlansForMeUseCase _getNewPlans;

  LunaHomeCubit(
    this._getProfile,
    this._getFollowUps,
    this._getRecommendations,
    this._answer,
    this._dismiss,
    this._getPlans,
    this._getUpcoming,
    this._reminders,
    this._getNewPlans,
  ) : super(const LunaLoading());

  bool _checkingPlans = false;

  /// Avisa en el teléfono de planes nuevos que coinciden con tus gustos.
  /// Se llama al abrir Inicio y al volver a la app.
  Future<void> checkNewPlans() async {
    if (_checkingPlans) return;
    _checkingPlans = true;
    try {
      final r = await _getNewPlans();
      await r.fold((_) async {}, (plans) async {
        for (final p in plans) {
          try {
            await _reminders.showNewPlan(
              planId: p.id,
              title: 'Un plan para ti: ${p.title}',
              body: p.reason.isNotEmpty
                  ? '${p.reason.replaceFirst('Te gusta: ', 'Te gusta ').trim()} · ${p.place}. ¿Te apuntas?'
                  : '${p.place}. ¿Te apuntas?',
            );
          } catch (_) {
            // Sin permiso de notificaciones: el plan igual sale en Inicio.
          }
        }
      });
    } finally {
      _checkingPlans = false;
    }
  }

  /// Programa en el teléfono los seguimientos de Luna a la hora elegida.
  Future<void> _scheduleReminders() async {
    final r = await _getUpcoming();
    await r.fold((_) async {}, (u) async {
      try {
        await _reminders.replaceAll([
          for (final (f, day) in u.items)
            Reminder(
              id: f.id,
              body: f.question,
              when: DateTime(day.year, day.month, day.day, u.checkinHour),
            ),
        ]);
      } catch (_) {
        // Sin permiso de notificaciones: los seguimientos siguen en Inicio.
      }
    });
  }

  Future<void> load() async {
    final profile = await _getProfile();
    if (isClosed) return;
    await profile.fold(
      (f) async => emit(LunaFailed.from(f)),
      (p) async {
        final followUps = await _getFollowUps();
        final recs = await _getRecommendations(limit: 2);
        final plans = await _getPlans();
        if (isClosed) return;
        final open = plans
            .getOrElse(() => const [])
            .where((pl) => !pl.isMember && !pl.isFull)
            .toList();
        emit(
          LunaLoaded(
            LunaHomeData(
              profile: p,
              followUps: followUps.getOrElse(() => const []),
              suggestions: recs.getOrElse(() => const []),
              planForYou: open.isEmpty ? null : open.first,
            ),
          ),
        );
        unawaited(_scheduleReminders());
        unawaited(checkNewPlans());
      },
    );
  }

  Future<void> answerFollowUp(int id, int mood, String text) async {
    _removeFollowUp(id);
    await _answer(id, mood: mood, text: text);
  }

  Future<void> dismissFollowUp(int id) async {
    _removeFollowUp(id);
    await _dismiss(id);
  }

  void _removeFollowUp(int id) {
    final s = state;
    if (s is LunaLoaded<LunaHomeData>) {
      emit(
        LunaLoaded(
          s.data.copyWith(
            followUps: s.data.followUps.where((f) => f.id != id).toList(),
          ),
        ),
      );
    }
  }
}

// ─────────────────────────── Memoria ───────────────────────────
class MemoryScreenData extends Equatable {
  final List<MemoryEntity> memories;
  final bool learningEnabled;

  const MemoryScreenData(
      {required this.memories, required this.learningEnabled});

  @override
  List<Object?> get props => [memories, learningEnabled];
}

class MemoryCubit extends Cubit<LunaLoad<MemoryScreenData>> {
  final GetMemoriesUseCase _get;
  final GetLunaProfileUseCase _getProfile;
  final UpdateLunaProfileUseCase _updateProfile;
  final DeleteMemoryUseCase _delete;
  final ConfirmMemoryUseCase _confirm;
  final UpdateMemoryUseCase _update;
  final ForgetAllMemoriesUseCase _forgetAll;

  MemoryCubit(this._get, this._getProfile, this._updateProfile, this._delete,
      this._confirm, this._update, this._forgetAll)
      : super(const LunaLoading());

  Future<void> load() async {
    final memories = await _get();
    final profile = await _getProfile();
    if (isClosed) return;
    memories.fold(
      (f) => emit(LunaFailed.from(f)),
      (list) => emit(
        LunaLoaded(
          MemoryScreenData(
            memories: list,
            learningEnabled:
                profile.fold((_) => true, (p) => p.learningEnabled),
          ),
        ),
      ),
    );
  }

  Future<void> delete(int id) async {
    _replace((list) => list.where((m) => m.id != id).toList());
    await _delete(id);
  }

  Future<void> confirm(int id) async {
    final r = await _confirm(id);
    r.fold(
        (_) {},
        (m) =>
            _replace((list) => list.map((x) => x.id == id ? m : x).toList()));
  }

  Future<void> edit(int id, String text) async {
    final r = await _update(id, text);
    r.fold(
        (_) {},
        (m) =>
            _replace((list) => list.map((x) => x.id == id ? m : x).toList()));
  }

  Future<void> forgetAll() async {
    await _forgetAll();
    _replace((_) => const []);
  }

  Future<void> setLearning(bool enabled) async {
    final s = state;
    if (s is! LunaLoaded<MemoryScreenData>) return;
    emit(LunaLoaded(
        MemoryScreenData(memories: s.data.memories, learningEnabled: enabled)));
    await _updateProfile({'learning_enabled': enabled});
  }

  void _replace(List<MemoryEntity> Function(List<MemoryEntity>) change) {
    final s = state;
    if (s is LunaLoaded<MemoryScreenData>) {
      emit(LunaLoaded(MemoryScreenData(
          memories: change(s.data.memories),
          learningEnabled: s.data.learningEnabled)));
    }
  }
}

// ─────────────────────────── Actividades ───────────────────────────
/// Carga recomendaciones (para una necesidad o en general) y registra el
/// antes/después de cada actividad.
class RecommendationsCubit extends Cubit<LunaLoad<List<ContentItemEntity>>> {
  final GetRecommendationsUseCase _get;
  final SendActivityFeedbackUseCase _feedback;
  final LunaNeed? need;
  final int limit;

  RecommendationsCubit(this._get, this._feedback, {this.need, this.limit = 3})
      : super(const LunaLoading());

  Future<void> load() async {
    final r = await _get(need: need, limit: limit);
    if (isClosed) return;
    r.fold((f) => emit(LunaFailed.from(f)), (items) => emit(LunaLoaded(items)));
  }

  Future<void> sendFeedback(ActivityFeedbackInput input) async {
    await _feedback(input);
    if (input.hide) {
      final s = state;
      if (s is LunaLoaded<List<ContentItemEntity>>) {
        emit(
            LunaLoaded(s.data.where((i) => i.slug != input.activity).toList()));
      }
    }
  }
}

class WhatWorksCubit extends Cubit<LunaLoad<List<WhatWorksEntity>>> {
  final GetWhatWorksUseCase _get;
  WhatWorksCubit(this._get) : super(const LunaLoading());

  Future<void> load() async {
    final r = await _get();
    if (isClosed) return;
    r.fold((f) => emit(LunaFailed.from(f)), (rows) => emit(LunaLoaded(rows)));
  }
}

// ─────────────────────────── Ayuda ───────────────────────────
class HelpData extends Equatable {
  final List<HelpLineEntity> lines;
  final String trustedName;
  final String trustedPhone;

  const HelpData(
      {required this.lines, this.trustedName = '', this.trustedPhone = ''});

  @override
  List<Object?> get props => [lines, trustedName, trustedPhone];
}

/// Líneas de Perú por si el servidor no responde: la ayuda nunca debe
/// depender de tener conexión. VERIFICAR antes de publicar.
const _fallbackHelpLines = [
  HelpLineEntity(
      name: 'Línea 113, opción 5',
      number: '113',
      description: 'Salud mental · gratuita · 24 horas'),
  HelpLineEntity(
      name: 'SAMU',
      number: '106',
      description: 'Emergencias · si estás en peligro inmediato',
      isEmergency: true),
];

class HelpCubit extends Cubit<HelpData> {
  final GetHelpLinesUseCase _getLines;
  final GetLunaProfileUseCase _getProfile;

  HelpCubit(this._getLines, this._getProfile)
      : super(const HelpData(lines: _fallbackHelpLines));

  Future<void> load() async {
    final lines = await _getLines();
    final profile = await _getProfile();
    if (isClosed) return;
    emit(
      HelpData(
        lines: lines.fold((_) => _fallbackHelpLines,
            (l) => l.isEmpty ? _fallbackHelpLines : l),
        trustedName: profile.fold((_) => '', (p) => p.trustedContactName),
        trustedPhone: profile.fold((_) => '', (p) => p.trustedContactPhone),
      ),
    );
  }
}

// ─────────────────────────── Ajustes de Luna ───────────────────────────
class LunaSettingsCubit extends Cubit<LunaLoad<LunaProfileEntity>> {
  final GetLunaProfileUseCase _get;
  final UpdateLunaProfileUseCase _update;

  LunaSettingsCubit(this._get, this._update) : super(const LunaLoading());

  Future<void> load() async {
    final r = await _get();
    if (isClosed) return;
    r.fold((f) => emit(LunaFailed.from(f)), (p) => emit(LunaLoaded(p)));
  }

  Future<bool> save(Map<String, dynamic> changes) async {
    final r = await _update(changes);
    if (isClosed) return false;
    return r.fold((f) => false, (p) {
      emit(LunaLoaded(p));
      return true;
    });
  }
}

// ─────────────────────────── Onboarding ───────────────────────────
sealed class OnboardingStatus extends Equatable {
  const OnboardingStatus();
  @override
  List<Object?> get props => [];
}

final class OnboardingEditing extends OnboardingStatus {
  const OnboardingEditing();
}

final class OnboardingSaving extends OnboardingStatus {
  const OnboardingSaving();
}

final class OnboardingSaved extends OnboardingStatus {
  const OnboardingSaved();
}

final class OnboardingError extends OnboardingStatus {
  final String message;
  const OnboardingError(this.message);
  @override
  List<Object?> get props => [message];
}

class LunaOnboardingCubit extends Cubit<OnboardingStatus> {
  final SaveOnboardingUseCase _save;
  LunaOnboardingCubit(this._save) : super(const OnboardingEditing());

  Future<void> submit(OnboardingAnswers answers) async {
    emit(const OnboardingSaving());
    final r = await _save(answers);
    if (isClosed) return;
    r.fold((f) => emit(OnboardingError(f.message)),
        (_) => emit(const OnboardingSaved()));
  }
}

// ─────────────────────────── Planes ───────────────────────────
class PlansCubit extends Cubit<LunaLoad<List<PlanEntity>>> {
  final GetPlansUseCase _get;
  final JoinPlanUseCase _join;
  PlanKind? kind;

  PlansCubit(this._get, this._join) : super(const LunaLoading());

  Future<void> load({PlanKind? filter}) async {
    kind = filter;
    final r = await _get(kind: filter);
    if (isClosed) return;
    r.fold((f) => emit(LunaFailed.from(f)), (plans) => emit(LunaLoaded(plans)));
  }

  /// Devuelve un mensaje de error legible, o null si salió bien.
  Future<String?> join(int id) async {
    final r = await _join(id);
    if (isClosed) return null;
    return r.fold((f) => f.message, (plan) {
      final s = state;
      if (s is LunaLoaded<List<PlanEntity>>) {
        emit(LunaLoaded(s.data.map((p) => p.id == id ? plan : p).toList()));
      }
      return null;
    });
  }
}

class PlanDetailData extends Equatable {
  final PlanEntity plan;
  final List<PlanMessageEntity> messages;

  const PlanDetailData({required this.plan, this.messages = const []});

  @override
  List<Object?> get props => [plan, messages];
}

class PlanDetailCubit extends Cubit<LunaLoad<PlanDetailData>> {
  final GetPlanUseCase _get;
  final JoinPlanUseCase _join;
  final LeavePlanUseCase _leave;
  final CancelPlanUseCase _cancel;
  final ReportPlanUseCase _report;
  final GetPlanMessagesUseCase _messages;
  final SendPlanMessageUseCase _send;
  final int planId;

  PlanDetailCubit(this._get, this._join, this._leave, this._cancel,
      this._report, this._messages, this._send, this.planId)
      : super(const LunaLoading());

  Future<void> load() async {
    final r = await _get(planId);
    if (isClosed) return;
    await r.fold((f) async => emit(LunaFailed.from(f)), (plan) async {
      final msgs = plan.isMember
          ? (await _messages(planId)).getOrElse(() => const [])
          : <PlanMessageEntity>[];
      if (!isClosed)
        emit(LunaLoaded(PlanDetailData(plan: plan, messages: msgs)));
    });
  }

  Future<String?> join() async => _applyPlan(await _join(planId));
  Future<String?> leave() async => _applyPlan(await _leave(planId));

  String? _applyPlan(Either<Failure, PlanEntity> result) =>
      result.fold((f) => f.message, (_) {
        load();
        return null;
      });

  Future<bool> cancel() async => (await _cancel(planId)).isRight();

  Future<bool> report(String reason, {bool block = false}) async =>
      (await _report(planId, reason, block: block)).isRight();

  Future<String?> send(String text) async {
    final s = state;
    if (s is! LunaLoaded<PlanDetailData> || text.trim().isEmpty) return null;
    final r = await _send(planId, text.trim());
    if (isClosed) return null;
    return r.fold((f) => f.message, (msg) {
      emit(LunaLoaded(PlanDetailData(
          plan: s.data.plan, messages: [...s.data.messages, msg])));
      return null;
    });
  }
}

sealed class PlanCreateStatus extends Equatable {
  const PlanCreateStatus();
  @override
  List<Object?> get props => [];
}

final class PlanCreateIdle extends PlanCreateStatus {
  const PlanCreateIdle();
}

final class PlanCreateSubmitting extends PlanCreateStatus {
  const PlanCreateSubmitting();
}

final class PlanCreateDone extends PlanCreateStatus {
  final PlanEntity plan;
  const PlanCreateDone(this.plan);
  @override
  List<Object?> get props => [plan];
}

final class PlanCreateError extends PlanCreateStatus {
  final String message;
  const PlanCreateError(this.message);
  @override
  List<Object?> get props => [message];
}

class PlanCreateCubit extends Cubit<PlanCreateStatus> {
  final CreatePlanUseCase _create;
  PlanCreateCubit(this._create) : super(const PlanCreateIdle());

  Future<void> submit(NewPlan plan) async {
    emit(const PlanCreateSubmitting());
    final r = await _create(plan);
    if (isClosed) return;
    r.fold((f) => emit(PlanCreateError(f.message)),
        (p) => emit(PlanCreateDone(p)));
  }
}

// ─────────────────────────── Historia para dormir ───────────────────────────
class StoryCubit extends Cubit<LunaLoad<StoryEntity>> {
  final GetStoryUseCase _get;
  StoryCubit(this._get) : super(const LunaLoading());

  Future<void> load() async {
    emit(const LunaLoading());
    final r = await _get();
    if (isClosed) return;
    r.fold((f) => emit(LunaFailed.from(f)), (s) => emit(LunaLoaded(s)));
  }
}

// ─────────────────────────── Dosis de risa ───────────────────────────
class DoseState extends Equatable {
  final int index;
  final String? learned;
  const DoseState({this.index = 0, this.learned});
  @override
  List<Object?> get props => [index, learned];
}

class DoseCubit extends Cubit<DoseState> {
  final SendActivityFeedbackUseCase _feedback;
  DoseCubit(this._feedback) : super(const DoseState());

  /// [variant]: categoría de humor del video, para que Luna aprenda qué
  /// tipo de humor te gusta.
  Future<void> rate(
      {required String activity,
      required bool liked,
      required String label,
      String variant = ''}) async {
    emit(DoseState(
      index: state.index,
      learned: liked
          ? 'Luna aprendió: te gusta $label 💜'
          : 'Luna aprendió: menos de $label',
    ));
    await _feedback(ActivityFeedbackInput(
        activity: activity, variant: variant, need: 'laugh', liked: liked));
  }

  void next() => emit(DoseState(index: state.index + 1));
}
