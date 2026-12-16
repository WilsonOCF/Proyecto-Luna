import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/bouncy_tap.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

String formatPlanDate(DateTime d) {
  final s = DateFormat('EEE d MMM · h:mm a', 'es').format(d);
  return s[0].toUpperCase() + s.substring(1);
}

// ─────────────────────────── Lista ───────────────────────────
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LunaAuthGate(
      message:
          'Crea tu cuenta para ver planes y apuntarte con personas que comparten tus gustos.',
      child: BlocProvider(
        create: (_) => sl<PlansCubit>()..load(),
        child: const _PlansBody(),
      ),
    );
  }
}

class _PlansBody extends StatelessWidget {
  const _PlansBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlansCubit>();
    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () => cubit.load(filter: cubit.kind),
            child: BlocBuilder<PlansCubit, LunaLoad<List<PlanEntity>>>(
              builder: (context, state) => ListView(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.horizontalPaddingLg,
                    0,
                    AppSpacing.horizontalPaddingLg,
                    lunaBottomInset(context) + 60),
                children: [
                  const LunaScreenTitle('Planes',
                      trailing: ProfileAvatarButton()),
                  Text(
                    'Personas con gustos en común, siempre en lugares públicos.',
                    style: ThemeTextStyles.bodySmall(context)
                        .copyWith(color: context.extra.secondaryTextColor),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                              label: const Text('Todos'),
                              selected: cubit.kind == null,
                              onSelected: (_) => cubit.load()),
                        ),
                        for (final m in planKindMetas)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              avatar: Kawaii(m.illustration, size: 20),
                              label: Text(m.label),
                              selected: cubit.kind == m.kind,
                              onSelected: (_) => cubit.load(filter: m.kind),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  switch (state) {
                    LunaLoading() => const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator())),
                    LunaFailed(:final message) => LunaErrorView(
                        message: message,
                        onRetry: () => cubit.load(filter: cubit.kind)),
                    LunaLoaded(:final data) when data.isEmpty => LunaCard(
                        child: Column(
                          children: [
                            const Kawaii('together', size: 80),
                            const SizedBox(height: 6),
                            Text('Aún no hay planes por aquí',
                                style: ThemeTextStyles.titleMedium(context)),
                            Text(
                              '¡Sé la primera persona en proponer uno!',
                              style: ThemeTextStyles.bodySmall(context)
                                  .copyWith(
                                      color: context.extra.secondaryTextColor),
                            ),
                          ],
                        ),
                      ),
                    LunaLoaded(:final data) => Column(
                        children: [for (final p in data) _PlanCard(plan: p)]),
                  },
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 20,
          bottom: lunaBottomInset(context) - 30,
          child: FloatingActionButton.extended(
            heroTag: 'crear-plan',
            backgroundColor: AppColors.primaryButtonFill,
            foregroundColor: Colors.white,
            onPressed: () async {
              final created = await context.push<bool>(AppRoutes.planCreate);
              if (created == true) cubit.load(filter: cubit.kind);
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Crear plan'),
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final PlanEntity plan;
  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final meta = planKindMeta(plan.kind);
    final cubit = context.read<PlansCubit>();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LunaCard(
        onTap: () async {
          await context.push(AppRoutes.planDetail, extra: plan.id);
          cubit.load(filter: cubit.kind);
        },
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                      color: meta.color,
                      borderRadius: BorderRadius.circular(18)),
                  alignment: Alignment.center,
                  child: Kawaii(meta.illustration, size: 46),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.title,
                          style: ThemeTextStyles.titleMedium(context)),
                      Text(
                        '${formatPlanDate(plan.startsAt)} · ${plan.place}',
                        style: ThemeTextStyles.bodySmall(context)
                            .copyWith(color: context.extra.secondaryTextColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _Faces(names: plan.memberNames),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${plan.membersCount} de ${plan.capacity}',
                    style: ThemeTextStyles.labelMedium(context)
                        .copyWith(color: context.extra.secondaryTextColor),
                  ),
                ),
                if (plan.isMember)
                  const Chip(
                      label: Text('Apuntado'),
                      avatar: Icon(Icons.check_rounded, size: 16))
                else
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: context.extra.primaryColor),
                    onPressed: plan.isFull
                        ? null
                        : () async {
                            final error = await cubit.join(plan.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(error ??
                                        'Te apuntaste. Luna te recordará el plan 💜')),
                              );
                            }
                          },
                    child: Text(plan.isFull ? 'Lleno' : 'Me apunto'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Faces extends StatelessWidget {
  final List<String> names;
  const _Faces({required this.names});

  static const _colors = [
    AppColors.lunaTilePeach,
    AppColors.lunaTileLilac,
    AppColors.lunaTileButter,
    AppColors.lavenderLilac
  ];

  @override
  Widget build(BuildContext context) {
    final shown = names.take(4).toList();
    return SizedBox(
      width: shown.isEmpty ? 0 : 20.0 * shown.length + 10,
      height: 30,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * 20.0,
              child: CircleAvatar(
                radius: 15,
                backgroundColor: context.extra.cardBackgroundColor,
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: _colors[i % _colors.length],
                  child: Text(
                    shown[i].isEmpty ? '?' : shown[i][0].toUpperCase(),
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.sunriseOnBackground),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Detalle + chat ───────────────────────────
class PlanDetailScreen extends StatefulWidget {
  final int planId;
  const PlanDetailScreen({super.key, required this.planId});

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  final _msg = TextEditingController();

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _report(PlanDetailCubit cubit) async {
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('¿Qué pasa con este plan?')),
            for (final r in [
              'Parece falso o engañoso',
              'Contenido inapropiado',
              'No es en un lugar público',
              'Me hizo sentir incómodo'
            ])
              ListTile(title: Text(r), onTap: () => Navigator.pop(ctx, r)),
          ],
        ),
      ),
    );
    if (reason == null) return;
    final ok = await cubit.report(reason, block: true);
    if (!mounted) return;
    _toast(ok
        ? 'Gracias. Revisaremos el plan y no verás más planes de esta persona.'
        : 'No se pudo enviar el reporte');
    if (ok) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PlanDetailCubit>(param1: widget.planId)..load(),
      child: BlocBuilder<PlanDetailCubit, LunaLoad<PlanDetailData>>(
        builder: (context, state) {
          final cubit = context.read<PlanDetailCubit>();
          return Scaffold(
            appBar: AppBar(
              title: const Text('Plan'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                if (state is LunaLoaded<PlanDetailData> &&
                    !state.data.plan.isOwner)
                  IconButton(
                      tooltip: 'Reportar',
                      icon: const Icon(Icons.flag_outlined),
                      onPressed: () => _report(cubit)),
              ],
            ),
            body: switch (state) {
              LunaLoading() => const Center(child: CircularProgressIndicator()),
              LunaFailed(:final message) =>
                LunaErrorView(message: message, onRetry: cubit.load),
              LunaLoaded(:final data) => _detail(context, cubit, data),
            },
          );
        },
      ),
    );
  }

  Widget _detail(
      BuildContext context, PlanDetailCubit cubit, PlanDetailData data) {
    final plan = data.plan;
    final meta = planKindMeta(plan.kind);
    final muted = ThemeTextStyles.bodySmall(context)
        .copyWith(color: context.extra.secondaryTextColor);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
                AppSpacing.horizontalPaddingLg, 16),
            children: [
              LunaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                              color: meta.color,
                              borderRadius: BorderRadius.circular(18)),
                          alignment: Alignment.center,
                          child: Kawaii(meta.illustration, size: 50),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(plan.title,
                                  style: ThemeTextStyles.titleLarge(context)),
                              Text('Organiza ${plan.ownerName}', style: muted),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _info(context, Icons.location_on_rounded,
                        '${plan.place} (lugar público)'),
                    _info(context, Icons.calendar_month_rounded,
                        formatPlanDate(plan.startsAt)),
                    _info(context, Icons.group_rounded,
                        '${plan.membersCount} de ${plan.capacity} personas: ${plan.memberNames.join(', ')}'),
                    if (plan.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('“${plan.description}”',
                          style: ThemeTextStyles.bodyMedium(context)),
                    ],
                    _ContactRow(plan: plan),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (context.extra.primaryColor ?? AppColors.primary)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_rounded,
                        color: AppColors.primaryButtonFill),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Quedan en un lugar público. Comparte tu ubicación con alguien de confianza y reporta cualquier conducta rara.',
                        style: ThemeTextStyles.bodySmall(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (plan.isOwner)
                OutlinedButton(
                  onPressed: () async {
                    if (await cubit.cancel() && context.mounted) {
                      _toast('Plan cancelado');
                      context.pop(true);
                    }
                  },
                  child: const Text('Cancelar mi plan'),
                )
              else if (plan.isMember)
                OutlinedButton(
                  onPressed: () async {
                    final e = await cubit.leave();
                    if (mounted) _toast(e ?? 'Saliste del plan');
                  },
                  child: const Text('Salir del plan'),
                )
              else
                LunaPrimaryButton(
                  label: plan.isFull ? 'El plan está lleno' : 'Me apunto',
                  onPressed: plan.isFull
                      ? null
                      : () async {
                          final e = await cubit.join();
                          if (mounted)
                            _toast(e ??
                                'Te apuntaste. Luna te recordará el plan 💜');
                        },
                ),
              if (plan.isMember) ...[
                const LunaSectionTitle('Chat del plan'),
                if (data.messages.isEmpty)
                  Text('Aún no hay mensajes. Saluda al grupo 👋', style: muted)
                else
                  for (final m in data.messages) _Bubble(message: m),
              ],
            ],
          ),
        ),
        if (plan.isMember)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msg,
                      maxLength: 500,
                      decoration: const InputDecoration(
                          hintText: 'Escribe al grupo…', counterText: ''),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send_rounded,
                        color: context.extra.primaryColor),
                    onPressed: () async {
                      final text = _msg.text;
                      _msg.clear();
                      final e = await cubit.send(text);
                      if (e != null && mounted) _toast(e);
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _info(BuildContext context, IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Icon(icon, size: 18, color: context.extra.primaryColor),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text, style: ThemeTextStyles.bodyMedium(context))),
          ],
        ),
      );
}

class _Bubble extends StatelessWidget {
  final PlanMessageEntity message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) => Align(
        alignment:
            message.isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: message.isMine
                ? context.extra.primaryColor
                : AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!message.isMine)
                Text(message.author,
                    style: ThemeTextStyles.labelSmall(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.sunriseOnBackground)),
              Text(
                message.text,
                style: ThemeTextStyles.bodyMedium(context).copyWith(
                    color: message.isMine
                        ? Colors.white
                        : AppColors.sunriseOnBackground),
              ),
            ],
          ),
        ),
      );
}

// ─────────────────────────── Crear plan ───────────────────────────
class PlanCreateScreen extends StatefulWidget {
  const PlanCreateScreen({super.key});

  @override
  State<PlanCreateScreen> createState() => _PlanCreateScreenState();
}

class _PlanCreateScreenState extends State<PlanCreateScreen> {
  PlanKind _kind = PlanKind.cine;
  final _what = TextEditingController();
  final _where = TextEditingController();
  final _details = TextEditingController();
  final _phone = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);
  int _capacity = 4;
  bool _ack = false;

  @override
  void dispose() {
    _what.dispose();
    _where.dispose();
    _details.dispose();
    _phone.dispose();
    super.dispose();
  }

  DateTime get _startsAt =>
      DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  bool get _valid =>
      _ack && _what.text.trim().length >= 3 && _where.text.trim().length >= 3;

  @override
  Widget build(BuildContext context) {
    final meta = planKindMeta(_kind);
    final label = ThemeTextStyles.titleSmall(context);
    return BlocProvider(
      create: (_) => sl<PlanCreateCubit>(),
      child: BlocConsumer<PlanCreateCubit, PlanCreateStatus>(
        listener: (context, status) {
          if (status is PlanCreateDone) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content:
                    Text('¡Plan publicado! Luna te recordará ese día 💜')));
            context.pop(true);
          } else if (status is PlanCreateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(status.message)));
          }
        },
        builder: (context, status) => Scaffold(
          appBar: AppBar(
              title: const Text('Crear plan'),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0),
          body: ListView(
            padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
                AppSpacing.horizontalPaddingLg, 40),
            children: [
              Text('1. ¿Qué tipo de plan es?', style: label),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final m in planKindMetas)
                    BouncyTap(
                      onTap: () => setState(() => _kind = m.kind),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: m.color,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: _kind == m.kind
                                  ? AppColors.primaryButtonFill
                                  : Colors.transparent,
                              width: 2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Kawaii(m.illustration, size: 40),
                            Text(
                              m.label,
                              style: ThemeTextStyles.labelSmall(context)
                                  .copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.sunriseOnBackground),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('2. ¿Qué quieres hacer?', style: label),
              TextField(
                  controller: _what,
                  maxLength: 120,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: meta.whatHint)),
              Text('3. ¿Dónde? (lugar público)', style: label),
              TextField(
                  controller: _where,
                  maxLength: 160,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: meta.whereHint)),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text(DateFormat('d MMM', 'es').format(_date)),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 90)),
                        );
                        if (d != null) setState(() => _date = d);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule_rounded),
                      label: Text(_time.format(context)),
                      onPressed: () async {
                        final t = await showTimePicker(
                            context: context, initialTime: _time);
                        if (t != null) setState(() => _time = t);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('4. ¿Cuántos lugares hay?', style: label),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _capacity > 2
                        ? () => setState(() => _capacity--)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('$_capacity',
                        style: ThemeTextStyles.headlineSmall(context)),
                  ),
                  IconButton.filledTonal(
                    onPressed: _capacity < 12
                        ? () => setState(() => _capacity++)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'personas, contigo incluido/a',
                      style: ThemeTextStyles.bodySmall(context)
                          .copyWith(color: context.extra.secondaryTextColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _details,
                maxLength: 600,
                maxLines: 3,
                decoration:
                    const InputDecoration(hintText: 'Cuéntales más (opcional)'),
              ),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                maxLength: 20,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone_rounded),
                  labelText: 'Tu celular (opcional)',
                  hintText: 'Ej.: 987 654 321',
                  helperText:
                      'Solo lo verán quienes se apunten, por si el día del plan no hay internet.',
                  helperMaxLines: 2,
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _ack,
                onChanged: (v) => setState(() => _ack = v ?? false),
                title: Text(
                  'Entiendo que debemos quedar en un lugar público y que otras personas pueden reportar este plan.',
                  style: ThemeTextStyles.bodySmall(context),
                ),
              ),
              const SizedBox(height: 8),
              LunaPrimaryButton(
                label: 'Publicar plan',
                loading: status is PlanCreateSubmitting,
                onPressed: !_valid
                    ? null
                    : () {
                        if (_startsAt.isBefore(DateTime.now())) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('Elige una fecha y hora futuras.')));
                          return;
                        }
                        context.read<PlanCreateCubit>().submit(
                              NewPlan(
                                kind: _kind,
                                title: _what.text.trim(),
                                place: _where.text.trim(),
                                startsAt: _startsAt,
                                capacity: _capacity,
                                description: _details.text.trim(),
                                contactPhone: _phone.text.trim(),
                              ),
                            );
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Celular de quien organiza: visible solo para quienes se apuntaron.
class _ContactRow extends StatelessWidget {
  final PlanEntity plan;
  const _ContactRow({required this.plan});

  String get _digits {
    var d = plan.contactPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.length == 9) d = '51$d'; // número peruano sin código de país
    return d;
  }

  @override
  Widget build(BuildContext context) {
    if (!plan.hasContactPhone) return const SizedBox.shrink();
    final muted = ThemeTextStyles.bodySmall(context)
        .copyWith(color: context.extra.secondaryTextColor);
    if (plan.contactPhone.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          children: [
            Icon(Icons.lock_rounded,
                size: 16, color: context.extra.secondaryTextColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                  'Quien organiza dejó su celular. Lo verás al apuntarte.',
                  style: muted),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.isOwner
                ? 'Tu celular (lo ven quienes se apuntan): ${plan.contactPhone}'
                : 'Celular de ${plan.ownerName}: ${plan.contactPhone}',
            style: ThemeTextStyles.bodyMedium(context),
          ),
          if (!plan.isOwner) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.call_rounded),
                  label: const Text('Llamar'),
                  onPressed: () =>
                      launchUrl(Uri(scheme: 'tel', path: plan.contactPhone)),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('WhatsApp'),
                  onPressed: () => launchUrl(
                    Uri.parse('https://wa.me/$_digits'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
