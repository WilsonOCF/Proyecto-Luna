import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_load_state.dart';

/// "Recordé: …" arriba del chat, para que se entienda por qué Luna te conoce.
class LunaRecallBanner extends StatelessWidget {
  const LunaRecallBanner({super.key});

  String _short(MemoryEntity m) {
    var t = m.text.replaceFirst(
        RegExp(r'^(Te gusta|Te estresa|Tienes|Tu|Te)\s*:?\s*',
            caseSensitive: false),
        '');
    if (t.length > 28) t = '${t.substring(0, 28)}…';
    return t;
  }

  @override
  Widget build(BuildContext context) {
    if (!lunaAvailable()) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) => sl<MemoryCubit>()..load(),
      child: BlocBuilder<MemoryCubit, LunaLoad<MemoryScreenData>>(
        builder: (context, state) {
          if (state is! LunaLoaded<MemoryScreenData>)
            return const SizedBox.shrink();
          final shown = state.data.memories.where((m) => m.confirmed).toList();
          // Primero los eventos (lo más útil para un seguimiento).
          shown.sort((a, b) => (a.kind == MemoryKind.event ? 0 : 1)
              .compareTo(b.kind == MemoryKind.event ? 0 : 1));
          if (shown.isEmpty) return const SizedBox.shrink();
          return InkWell(
            onTap: () => context.push(AppRoutes.lunaMemory),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
              child: Row(
                children: [
                  Icon(Icons.psychology_rounded,
                      size: 16, color: context.extra.secondaryTextColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Recordé: ${shown.take(2).map(_short).join(' · ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeTextStyles.labelSmall(context)
                          .copyWith(color: context.extra.secondaryTextColor),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
