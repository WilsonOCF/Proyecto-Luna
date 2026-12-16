import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';

const _kindIcons = {
  MemoryKind.event: Icons.event_rounded,
  MemoryKind.like: Icons.favorite_rounded,
  MemoryKind.person: Icons.pets_rounded,
  MemoryKind.worry: Icons.cloud_rounded,
  MemoryKind.habit: Icons.headphones_rounded,
  MemoryKind.fact: Icons.lightbulb_rounded,
};

const _kindLabels = {
  MemoryKind.event: 'Evento',
  MemoryKind.like: 'Gusto',
  MemoryKind.person: 'Personas y mascotas',
  MemoryKind.worry: 'Preocupación',
  MemoryKind.habit: 'Hábito',
  MemoryKind.fact: 'Dato',
};

/// "Lo que Luna recuerda": ver, corregir, confirmar y borrar recuerdos.
class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MemoryCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
            title: const Text('Lo que Luna recuerda'),
            backgroundColor: Colors.transparent,
            elevation: 0),
        body: LunaAuthGate(
          allowGuests: true,
          message:
              'La memoria de Luna se guarda en tu cuenta para que te recuerde en todos tus dispositivos.',
          child: BlocBuilder<MemoryCubit, LunaLoad<MemoryScreenData>>(
            builder: (context, state) {
              final cubit = context.read<MemoryCubit>();
              return switch (state) {
                LunaLoading() =>
                  const Center(child: CircularProgressIndicator()),
                LunaFailed(:final message) =>
                  LunaErrorView(message: message, onRetry: cubit.load),
                LunaLoaded(:final data) => ListView(
                    padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg,
                        0, AppSpacing.horizontalPaddingLg, 40),
                    children: [
                      Text(
                        'Solo tú ves esto. Puedes corregir o borrar cualquier recuerdo y Luna lo olvidará.',
                        style: ThemeTextStyles.bodySmall(context)
                            .copyWith(color: context.extra.secondaryTextColor),
                      ),
                      const SizedBox(height: 12),
                      ..._pending(context, data, cubit),
                      LunaCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: data.memories.where((m) => m.confirmed).isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Image.asset(kLunaImage, width: 70),
                                    const SizedBox(height: 6),
                                    Text(
                                        'Luna aún no recuerda nada. Cuéntale algo 💜',
                                        style: ThemeTextStyles.bodyMedium(
                                            context)),
                                  ],
                                ),
                              )
                            : Column(
                                children: [
                                  for (final m in data.memories
                                      .where((m) => m.confirmed))
                                    _MemoryRow(memory: m, cubit: cubit),
                                ],
                              ),
                      ),
                      const SizedBox(height: 12),
                      LunaCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Luna aprende de mis conversaciones',
                                      style:
                                          ThemeTextStyles.titleSmall(context)),
                                  Text(
                                    'Si lo apagas, no guarda recuerdos nuevos.',
                                    style: ThemeTextStyles.bodySmall(context)
                                        .copyWith(
                                            color: context
                                                .extra.secondaryTextColor),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                                value: data.learningEnabled,
                                onChanged: cubit.setLearning),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _confirmForgetAll(context, cubit),
                        icon: const Icon(Icons.delete_sweep_rounded),
                        label: const Text('Olvidar todo'),
                      ),
                    ],
                  ),
              };
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _pending(
      BuildContext context, MemoryScreenData data, MemoryCubit cubit) {
    final pending = data.memories.where((m) => !m.confirmed).toList();
    if (pending.isEmpty) return const [];
    return [
      LunaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LunaTag('¿Quieres que lo recuerde?',
                icon: Icons.lock_outline_rounded),
            const SizedBox(height: 6),
            Text(
              'Esto parece algo personal. Luna solo lo usará si tú lo confirmas.',
              style: ThemeTextStyles.bodySmall(context)
                  .copyWith(color: context.extra.secondaryTextColor),
            ),
            for (final m in pending)
              Row(
                children: [
                  Expanded(
                      child: Text(m.text,
                          style: ThemeTextStyles.bodyMedium(context))),
                  TextButton(
                      onPressed: () => cubit.confirm(m.id),
                      child: const Text('Sí')),
                  TextButton(
                      onPressed: () => cubit.delete(m.id),
                      child: const Text('No')),
                ],
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ];
  }

  Future<void> _confirmForgetAll(
      BuildContext context, MemoryCubit cubit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Olvidar todo?'),
        content: const Text(
            'Luna borrará todo lo que recuerda de ti. No se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Olvidar todo')),
        ],
      ),
    );
    if (ok == true) await cubit.forgetAll();
  }
}

class _MemoryRow extends StatelessWidget {
  final MemoryEntity memory;
  final MemoryCubit cubit;
  const _MemoryRow({required this.memory, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final date = memory.eventDate;
    final subtitle = [
      _kindLabels[memory.kind]!,
      if (date != null)
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}',
      if (memory.source == 'onboarding') 'al conocer a Luna',
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(_kindIcons[memory.kind], color: context.extra.primaryColor),
      title: Text(memory.text, style: ThemeTextStyles.bodyMedium(context)),
      subtitle: Text(subtitle,
          style: ThemeTextStyles.labelSmall(context)
              .copyWith(color: context.extra.secondaryTextColor)),
      onTap: () => _edit(context),
      trailing: IconButton(
        tooltip: 'Olvidar',
        icon: Icon(Icons.delete_outline_rounded,
            color: context.extra.secondaryTextColor),
        onPressed: () {
          cubit.delete(memory.id);
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Luna olvidó ese recuerdo')));
        },
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final controller = TextEditingController(text: memory.text);
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Corregir recuerdo'),
        content:
            TextField(controller: controller, maxLength: 200, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Guardar')),
        ],
      ),
    );
    controller.dispose();
    if (text != null && text.length >= 3 && text != memory.text)
      await cubit.edit(memory.id, text);
  }
}
