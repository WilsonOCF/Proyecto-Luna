import 'package:equatable/equatable.dart';

/// Tipos de recuerdo que guarda Luna (coinciden con el backend).
enum MemoryKind { event, like, person, worry, habit, fact }

MemoryKind memoryKindFrom(String value) => MemoryKind.values.firstWhere(
      (k) => k.name == value,
      orElse: () => MemoryKind.fact,
    );

class MemoryEntity extends Equatable {
  final int id;
  final MemoryKind kind;
  final String text;
  final DateTime? eventDate;
  final bool confirmed;
  final bool sensitive;
  final String source;

  const MemoryEntity({
    required this.id,
    required this.kind,
    required this.text,
    this.eventDate,
    this.confirmed = true,
    this.sensitive = false,
    this.source = 'chat',
  });

  @override
  List<Object?> get props =>
      [id, kind, text, eventDate, confirmed, sensitive, source];
}

class FollowUpEntity extends Equatable {
  final int id;
  final String question;
  final String memoryText;

  const FollowUpEntity(
      {required this.id, required this.question, this.memoryText = ''});

  @override
  List<Object?> get props => [id, question, memoryText];
}

/// Necesidades de la pestaña Actividades.
enum LunaNeed { calm, laugh, distract, sleep, focus, energy }

class ContentItemEntity extends Equatable {
  final String slug;
  final String kind; // activity | video | sound | playlist
  final String title;
  final String subtitle;
  final String url;
  final String asset; // ruta interna: breathing, sudoku, draw, chat…
  final String illustration;
  final int durationMin;
  final List<String> needs;
  final String why;

  /// Pasos de una sesión guiada ({text, seconds}) o videos de la dosis ({text, subtitle, url, illustration}).
  final List<Map<String, dynamic>> steps;

  const ContentItemEntity({
    required this.slug,
    required this.kind,
    required this.title,
    this.subtitle = '',
    this.url = '',
    this.asset = '',
    this.illustration = '',
    this.durationMin = 5,
    this.needs = const [],
    this.why = '',
    this.steps = const [],
  });

  @override
  List<Object?> get props => [
        slug,
        kind,
        title,
        subtitle,
        url,
        asset,
        illustration,
        durationMin,
        needs,
        why
      ];
}

class WhatWorksEntity extends Equatable {
  final String activity;
  final String title;
  final int helped;
  final int total;
  final double rate;

  const WhatWorksEntity({
    required this.activity,
    required this.title,
    required this.helped,
    required this.total,
    required this.rate,
  });

  @override
  List<Object?> get props => [activity, title, helped, total, rate];
}

class LunaProfileEntity extends Equatable {
  final bool learningEnabled;
  final bool onboardingDone;
  final String nickname;
  final int checkinHour;
  final int quietStart;
  final int quietEnd;
  final String trustedContactName;
  final String trustedContactPhone;
  final int bondPoints;
  final int bondLevel;
  final int memoriesCount;

  const LunaProfileEntity({
    this.learningEnabled = true,
    this.onboardingDone = false,
    this.nickname = '',
    this.checkinHour = 21,
    this.quietStart = 23,
    this.quietEnd = 8,
    this.trustedContactName = '',
    this.trustedContactPhone = '',
    this.bondPoints = 0,
    this.bondLevel = 1,
    this.memoriesCount = 0,
  });

  /// Progreso hacia el siguiente nivel (0..1). 20 puntos por nivel.
  double get bondProgress => (bondPoints % 20) / 20;

  @override
  List<Object?> get props => [
        learningEnabled,
        onboardingDone,
        nickname,
        checkinHour,
        quietStart,
        quietEnd,
        trustedContactName,
        trustedContactPhone,
        bondPoints,
        bondLevel,
        memoriesCount,
      ];
}

class HelpLineEntity extends Equatable {
  final String name;
  final String number;
  final String description;
  final bool isEmergency;

  const HelpLineEntity({
    required this.name,
    required this.number,
    this.description = '',
    this.isEmergency = false,
  });

  @override
  List<Object?> get props => [name, number, description, isEmergency];
}

/// Tipos de plan (coinciden con el backend).
enum PlanKind {
  cine,
  teatro,
  estudio,
  aire_libre,
  comida,
  musica,
  deportes,
  juegos
}

PlanKind planKindFrom(String value) => PlanKind.values
    .firstWhere((k) => k.name == value, orElse: () => PlanKind.juegos);

class PlanEntity extends Equatable {
  final int id;
  final PlanKind kind;
  final String title;
  final String place;
  final DateTime startsAt;
  final int capacity;
  final String description;
  final String ownerName;
  final int membersCount;
  final List<String> memberNames;
  final bool isMember;
  final bool isOwner;

  /// Número de quien organiza: solo llega si eres organizador o te apuntaste.
  final String contactPhone;

  /// El organizador dejó número (aunque aún no lo puedas ver).
  final bool hasContactPhone;

  /// Por qué Luna te avisa de este plan (un gusto tuyo), si aplica.
  final String reason;

  const PlanEntity({
    required this.id,
    required this.kind,
    required this.title,
    required this.place,
    required this.startsAt,
    required this.capacity,
    this.description = '',
    this.ownerName = '',
    this.membersCount = 0,
    this.memberNames = const [],
    this.isMember = false,
    this.isOwner = false,
    this.contactPhone = '',
    this.hasContactPhone = false,
    this.reason = '',
  });

  bool get isFull => membersCount >= capacity;

  @override
  List<Object?> get props => [
        id,
        kind,
        title,
        place,
        startsAt,
        capacity,
        description,
        ownerName,
        membersCount,
        memberNames,
        isMember,
        isOwner,
        contactPhone,
        hasContactPhone,
        reason,
      ];
}

class PlanMessageEntity extends Equatable {
  final int id;
  final String text;
  final String author;
  final bool isMine;
  final DateTime createdAt;

  const PlanMessageEntity({
    required this.id,
    required this.text,
    required this.author,
    required this.isMine,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, text, author, isMine, createdAt];
}

/// Datos de un plan nuevo.
class NewPlan {
  final PlanKind kind;
  final String title;
  final String place;
  final DateTime startsAt;
  final int capacity;
  final String description;
  final String contactPhone;

  const NewPlan({
    required this.kind,
    required this.title,
    required this.place,
    required this.startsAt,
    required this.capacity,
    this.description = '',
    this.contactPhone = '',
  });
}

/// Lo que se contó al conocer a Luna.
class OnboardingAnswers {
  final String nickname;
  final List<String> stressors;
  final List<String> likes;
  final int? checkinHour;

  const OnboardingAnswers({
    this.nickname = '',
    this.stressors = const [],
    this.likes = const [],
    this.checkinHour,
  });
}

/// Antes/después de una actividad.
class ActivityFeedbackInput {
  final String activity;

  /// Variante dentro de la actividad (p. ej. la categoría de humor de un
  /// video de la dosis: 'animales'). Vacío si no aplica.
  final String variant;
  final String need;
  final int? moodBefore;
  final int? moodAfter;
  final bool? liked;
  final bool hide;

  const ActivityFeedbackInput({
    required this.activity,
    this.variant = '',
    this.need = '',
    this.moodBefore,
    this.moodAfter,
    this.liked,
    this.hide = false,
  });
}

class StoryEntity extends Equatable {
  final String title;
  final List<String> paragraphs;
  const StoryEntity({required this.title, required this.paragraphs});
  @override
  List<Object?> get props => [title, paragraphs];
}

class UpcomingFollowUps extends Equatable {
  final int checkinHour;
  final List<(FollowUpEntity, DateTime)> items; // seguimiento y su fecha
  const UpcomingFollowUps({required this.checkinHour, required this.items});
  @override
  List<Object?> get props => [checkinHour, items];
}
