import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/domain/entities/spotify_entities.dart';
import 'package:lueur/features/luna/domain/usecases/spotify_usecases.dart';
import 'package:lueur/features/luna/presentation/cubit/music_cubit.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:url_launcher/url_launcher.dart';

const _spotifyGreen = Color(0xFF1DB954);
const _spotifyBlack = Color(0xFF191414);

/// "Tu música con Luna": Spotify conectado, sugerencias de Luna y controles.
class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<MusicCubit>()..load(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Tu música con Luna'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              BlocBuilder<MusicCubit, MusicState>(
                builder: (context, s) => s is MusicReady
                    ? PopupMenuButton<String>(
                        onSelected: (_) =>
                            context.read<MusicCubit>().disconnect(),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                              value: 'out', child: Text('Desconectar Spotify')),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          body: BlocConsumer<MusicCubit, MusicState>(
            listenWhen: (a, b) => b is MusicReady && b.message != null,
            listener: (context, s) {
              final r = s as MusicReady;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(r.message!),
                  action: r.needsDeviceFor == null
                      ? null
                      : SnackBarAction(
                          label: 'Abrir Spotify',
                          onPressed: () => launchUrl(
                            Uri.parse(r.needsDeviceFor!.webUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                ),
              );
            },
            builder: (context, s) => switch (s) {
              MusicLoading() =>
                const Center(child: CircularProgressIndicator()),
              MusicNotConfigured() => const _NotConfigured(),
              MusicDisconnected(:final message) => _Connect(message: message),
              MusicReady() => _Ready(state: s),
            },
          ),
        ),
      );
}

class _NotConfigured extends StatelessWidget {
  const _NotConfigured();

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.all(AppSpacing.horizontalPaddingLg),
        children: [
          LunaCard(
            child: Column(
              children: [
                const Kawaii('note', size: 70),
                Text('Spotify aún no está configurado',
                    style: ThemeTextStyles.titleMedium(context)),
                const SizedBox(height: 6),
                Text(
                  'Falta el Client ID de la app de Spotify. Mientras tanto, puedes usar los sonidos relajantes de Luna.',
                  textAlign: TextAlign.center,
                  style: ThemeTextStyles.bodySmall(context)
                      .copyWith(color: context.extra.secondaryTextColor),
                ),
                const SizedBox(height: 12),
                LunaPrimaryButton(
                  label: 'Ir a sonidos',
                  onPressed: () =>
                      context.push(AppRoutes.lunaNeed, extra: LunaNeed.sleep),
                ),
              ],
            ),
          ),
        ],
      );
}

class _Connect extends StatelessWidget {
  final String? message;
  const _Connect({this.message});

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.all(AppSpacing.horizontalPaddingLg),
        children: [
          LunaCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Kawaii('note', size: 64),
                    const SizedBox(width: 6),
                    Image.asset(kLunaImage, width: 72),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Conecta tu Spotify',
                    style: ThemeTextStyles.editorialHeadline(context,
                        fontSize: 24)),
                const SizedBox(height: 6),
                Text(
                  'Luna te pondrá música según cómo te sientes y lo que le contaste. Suena en tu Spotify y la controlas desde aquí.',
                  textAlign: TextAlign.center,
                  style: ThemeTextStyles.bodySmall(context)
                      .copyWith(color: context.extra.secondaryTextColor),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _spotifyBlack,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => context.read<MusicCubit>().connect(),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                            radius: 10, backgroundColor: _spotifyGreen),
                        SizedBox(width: 10),
                        Text('Conectar con Spotify',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 10),
                  Text(message!,
                      textAlign: TextAlign.center,
                      style: ThemeTextStyles.bodySmall(context)
                          .copyWith(color: AppColors.lunaHelpRed)),
                ],
                const SizedBox(height: 10),
                Text(
                  'Para reproducir desde Luna necesitas la app de Spotify y una cuenta Premium. Puedes desconectarla cuando quieras.',
                  textAlign: TextAlign.center,
                  style: ThemeTextStyles.labelSmall(context)
                      .copyWith(color: context.extra.secondaryTextColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LunaCard(
            onTap: () =>
                context.push(AppRoutes.lunaNeed, extra: LunaNeed.sleep),
            child: Row(
              children: [
                const Kawaii('rain', size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                      '¿Sin Spotify? Usa los sonidos relajantes de Luna.',
                      style: ThemeTextStyles.bodyMedium(context)),
                ),
              ],
            ),
          ),
        ],
      );
}

class _Ready extends StatelessWidget {
  final MusicReady state;
  const _Ready({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MusicCubit>();
    final featured =
        state.moments.isNotEmpty && state.moments.first.playlists.isNotEmpty
            ? (state.moments.first, state.moments.first.playlists.first)
            : null;
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(AppSpacing.horizontalPaddingLg, 0,
                  AppSpacing.horizontalPaddingLg, 24),
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                        radius: 5, backgroundColor: _spotifyGreen),
                    const SizedBox(width: 6),
                    Text(
                      'Conectado como ${state.user.name}${state.user.isPremium ? '' : ' · sin Premium'}',
                      style: ThemeTextStyles.labelSmall(context)
                          .copyWith(color: context.extra.secondaryTextColor),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (featured != null) ...[
                  LunaCard(
                    child: Row(
                      children: [
                        Image.asset(kLunaImage, width: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const LunaTag('Luna eligió para ti'),
                              const SizedBox(height: 4),
                              Text(featured.$1.why,
                                  style: ThemeTextStyles.bodyMedium(context)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  LunaCard(
                    child: Column(
                      children: [
                        _Cover(
                            url: featured.$2.imageUrl,
                            illustration: featured.$1.illustration,
                            size: 150),
                        const SizedBox(height: 10),
                        Text(featured.$2.name,
                            textAlign: TextAlign.center,
                            style: ThemeTextStyles.titleMedium(context)),
                        Text(
                            'Playlist de Spotify · ${featured.$2.tracks} canciones',
                            style: ThemeTextStyles.bodySmall(context).copyWith(
                                color: context.extra.secondaryTextColor)),
                        const SizedBox(height: 12),
                        LunaPrimaryButton(
                          label: 'Reproducir',
                          icon: Icons.play_arrow_rounded,
                          onPressed: () => cubit.play(featured.$2),
                        ),
                      ],
                    ),
                  ),
                ],
                for (final m
                    in state.moments.skip(featured == null ? 0 : 1)) ...[
                  LunaSectionTitle(m.title),
                  if (m.playlists.isEmpty)
                    Text('No encontré playlists ahora.',
                        style: ThemeTextStyles.bodySmall(context))
                  else
                    LunaCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      child: Column(
                        children: [
                          for (final p in m.playlists.take(2))
                            _PlaylistRow(
                                playlist: p,
                                illustration: m.illustration,
                                subtitle: m.why),
                        ],
                      ),
                    ),
                ],
                if (state.myPlaylists.isNotEmpty) ...[
                  const LunaSectionTitle('Desde tu Spotify'),
                  LunaCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(
                      children: [
                        for (final p in state.myPlaylists.take(6))
                          _PlaylistRow(
                              playlist: p,
                              illustration: 'note',
                              subtitle: '${p.tracks} canciones'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (state.nowPlaying != null) _MiniPlayer(now: state.nowPlaying!),
      ],
    );
  }
}

class _PlaylistRow extends StatelessWidget {
  final SpotifyPlaylist playlist;
  final String illustration;
  final String subtitle;
  const _PlaylistRow(
      {required this.playlist,
      required this.illustration,
      required this.subtitle});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            _Cover(
                url: playlist.imageUrl, illustration: illustration, size: 50),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeTextStyles.titleSmall(context)),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeTextStyles.labelSmall(context)
                          .copyWith(color: context.extra.secondaryTextColor)),
                ],
              ),
            ),
            IconButton.filled(
              style: IconButton.styleFrom(
                  backgroundColor: context.extra.primaryColor),
              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
              onPressed: () => context.read<MusicCubit>().play(playlist),
            ),
          ],
        ),
      );
}

class _Cover extends StatelessWidget {
  final String? url;
  final String illustration;
  final double size;
  const _Cover(
      {required this.url, required this.illustration, required this.size});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size > 80 ? 22 : 14),
        child: SizedBox(
          width: size,
          height: size,
          child: url == null
              ? ColoredBox(
                  color: AppColors.lunaTileSage,
                  child: Center(child: Kawaii(illustration, size: size * 0.7)))
              : Image.network(url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => ColoredBox(
                        color: AppColors.lunaTileSage,
                        child: Center(
                            child: Kawaii(illustration, size: size * 0.7)),
                      )),
        ),
      );
}

class _MiniPlayer extends StatelessWidget {
  final SpotifyNowPlaying now;
  const _MiniPlayer({required this.now});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MusicCubit>();
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.extra.cardBackgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: context.extra.borderColor ?? Colors.transparent),
        ),
        child: Row(
          children: [
            _Cover(url: now.imageUrl, illustration: 'note', size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(now.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeTextStyles.titleSmall(context)),
                  Row(
                    children: [
                      const CircleAvatar(
                          radius: 4, backgroundColor: _spotifyGreen),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(now.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ThemeTextStyles.labelSmall(context).copyWith(
                                color: context.extra.secondaryTextColor)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(now.isPlaying
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded),
              onPressed: () => cubit.control(
                  now.isPlaying ? PlaybackAction.pause : PlaybackAction.resume),
            ),
            IconButton(
              icon: const Icon(Icons.skip_next_rounded),
              onPressed: () => cubit.control(PlaybackAction.next),
            ),
          ],
        ),
      ),
    );
  }
}
