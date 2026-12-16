import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre una actividad con el ciclo "antes → actividad → después" para que
/// Luna aprenda qué te funciona. [onFeedback] lo envía al cubit.
Future<void> launchLunaActivity(
  BuildContext context,
  ContentItemEntity item, {
  required String userId,
  required Future<void> Function(ActivityFeedbackInput input) onFeedback,
  LunaNeed? need,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);

  final before = await askMood(context,
      title: 'Antes de empezar…',
      subtitle: '¿Cómo te sientes ahora mismo? Así sabremos si te ayudó.');
  if (!context.mounted) return;

  var opened = true;
  switch (item.asset) {
    case 'breathing':
      await router
          .push(AppRoutes.breathing, extra: {'emoji': '😔', 'thoughts': ''});
    case 'sudoku':
      await router.push(AppRoutes.sudoku);
    case 'draw':
      await router
          .push(AppRoutes.freeDraw, extra: {'emoji': '😊', 'thoughts': ''});
    case 'chat':
      // Luna empieza la actividad en el chat.
      await router.push(AppRoutes.chat, extra: {
        'userId': userId,
        'emoji': '😌',
        'thoughts': item.slug == 'juego-palabras'
            ? '¿Jugamos a un juego de palabras? Tú empiezas.'
            : 'Quiero soltar algo que me preocupa.',
      });
    case 'guided':
      await router.push(AppRoutes.lunaGuided, extra: item);
    case 'story':
      await router.push(AppRoutes.lunaStory);
    case 'dose':
      await router.push(AppRoutes.lunaDose, extra: item);
    case 'music':
      // Playlists: se eligen y reproducen en "Tu música con Luna" (Spotify).
      await router.push(AppRoutes.lunaMusic);
    case 'sounds':
      await router.push(AppRoutes.lunaSounds);
    case 'plans':
      // Estudiar con alguien: lleva a Planes (no hay antes/después).
      router.go(AppRoutes.plans);
      return;
    default:
      if (item.url.isNotEmpty) {
        opened = await launchUrl(Uri.parse(item.url),
            mode: LaunchMode.externalApplication);
        if (opened && context.mounted) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Disfrútalo'),
              content: Text(
                  'Cuando termines "${item.title}", vuelve y cuéntale a Luna cómo te fue.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Ya terminé'))
              ],
            ),
          );
        }
      } else {
        opened = false;
        messenger.showSnackBar(const SnackBar(
            content: Text('Esta actividad llegará muy pronto a la app.')));
      }
  }
  if (!opened || !context.mounted) return;

  final after = await askMood(context, title: '¿Y ahora, cómo te sientes?');
  if (before == null && after == null) return;
  await onFeedback(
    ActivityFeedbackInput(
      activity: item.slug,
      need: need?.name ?? '',
      moodBefore: before,
      moodAfter: after,
    ),
  );
  if (before != null && after != null) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          after > before
              ? 'Luna aprendió: "${item.title}" te ayuda 💜'
              : 'Gracias por intentarlo. Luna probará otra cosa la próxima vez.',
        ),
      ),
    );
  }
}

/// Opciones extra de una sugerencia (no me recomiendes esto).
Future<void> showActivityOptions(
  BuildContext context,
  ContentItemEntity item, {
  required Future<void> Function(ActivityFeedbackInput input) onFeedback,
}) async {
  final hide = await showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Kawaii(item.illustration, size: 36),
            title: Text(item.title),
            subtitle: Text(item.why.isNotEmpty
                ? 'Luna lo sugirió porque: ${item.why.toLowerCase()}'
                : item.subtitle),
          ),
          ListTile(
            leading: const Icon(Icons.visibility_off_rounded),
            title: const Text('No me recomiendes esto'),
            onTap: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    ),
  );
  if (hide == true) {
    await onFeedback(ActivityFeedbackInput(activity: item.slug, hide: true));
  }
}
