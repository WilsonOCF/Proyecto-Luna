import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:video_player/video_player.dart';

/// Un video de la dosis de risa, guardado dentro de la app (assets/videos).
/// Clips de Mixkit (licencia gratuita, uso libre en apps).
class DoseVideo {
  final String asset;
  final String title;
  final String category; // se manda con 👍/👎 para que Luna aprenda tu humor
  final String label;
  const DoseVideo(this.asset, this.title, this.category, this.label);
}

const kDoseVideos = [
  DoseVideo('assets/videos/risa_1476.mp4',
      'Este perro no suelta la pelota ni en el río', 'animales', 'animales'),
  DoseVideo(
      'assets/videos/risa_4627.mp4',
      'Cuando limpias la casa con tu canción favorita',
      'absurdo',
      'humor absurdo'),
  DoseVideo('assets/videos/risa_1547.mp4',
      'Un gato encontró su nuevo hogar: un sombrero', 'animales', 'animales'),
  DoseVideo(
      'assets/videos/risa_3469.mp4',
      'Concierto en vivo… con un cucharón de micrófono',
      'absurdo',
      'humor absurdo'),
  DoseVideo('assets/videos/risa_34466.mp4',
      'La risa de bebé que te arregla el día', 'bebes', 'bebés'),
  DoseVideo('assets/videos/risa_44877.mp4', 'Ensayando pasos frente al espejo',
      'absurdo', 'humor absurdo'),
  DoseVideo('assets/videos/risa_1494.mp4',
      'Un pug con más energía que tú un lunes', 'animales', 'animales'),
  DoseVideo('assets/videos/risa_3363.mp4',
      'El dominó más satisfactorio del día', 'fails', 'cosas satisfactorias'),
  DoseVideo('assets/videos/risa_4576.mp4',
      'Cuando por fin te sale el código a la primera', 'sketches', 'sketches'),
  DoseVideo('assets/videos/risa_42736.mp4',
      'Este perro sonríe más que tú en foto grupal', 'animales', 'animales'),
];

/// Dosis de risa estilo TikTok: 10 videos dentro de la app, se desliza hacia
/// arriba. Al final, "Dosis completa" (a propósito no es scroll infinito).
class DoseScreen extends StatefulWidget {
  final ContentItemEntity item;
  const DoseScreen({super.key, required this.item});

  @override
  State<DoseScreen> createState() => _DoseScreenState();
}

class _DoseScreenState extends State<DoseScreen> {
  final _pages = PageController();
  int _current = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<DoseCubit>(),
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              PageView.builder(
                controller: _pages,
                scrollDirection: Axis.vertical,
                itemCount: kDoseVideos.length + 1,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (context, i) => i == kDoseVideos.length
                    ? const _DoseDone()
                    : _VideoPage(
                        video: kDoseVideos[i],
                        active: i == _current,
                        activity: widget.item.slug,
                      ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: Colors.white),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Text('Dosis de risa',
                          style: ThemeTextStyles.titleMedium(context)
                              .copyWith(color: Colors.white)),
                      const Spacer(),
                      if (_current < kDoseVideos.length)
                        Text(
                          '${_current + 1} / ${kDoseVideos.length}',
                          style: ThemeTextStyles.labelMedium(context)
                              .copyWith(color: Colors.white70),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _VideoPage extends StatefulWidget {
  final DoseVideo video;
  final bool active;
  final String activity;
  const _VideoPage(
      {required this.video, required this.active, required this.activity});

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  late final VideoPlayerController _c =
      VideoPlayerController.asset(widget.video.asset);
  bool _ready = false;
  bool? _vote;

  @override
  void initState() {
    super.initState();
    _c.setLooping(true);
    _c.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      if (widget.active) _c.play();
    });
  }

  @override
  void didUpdateWidget(covariant _VideoPage old) {
    super.didUpdateWidget(old);
    if (!_ready) return;
    widget.active ? _c.play() : _c.pause();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _vote_(bool liked) {
    setState(() => _vote = liked);
    context.read<DoseCubit>().rate(
          activity: widget.activity,
          liked: liked,
          label: widget.video.label,
          variant: widget.video.category,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(liked
            ? 'Luna aprendió: te gusta el humor de ${widget.video.label} 💜'
            : 'Luna aprendió: menos de ${widget.video.label}'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!_ready) return;
        setState(() => _c.value.isPlaying ? _c.pause() : _c.play());
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_ready)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                  width: _c.value.size.width,
                  height: _c.value.size.height,
                  child: VideoPlayer(_c)),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (_ready && !_c.value.isPlaying)
            const Center(
                child: Icon(Icons.play_arrow_rounded,
                    size: 90, color: Colors.white70)),
          // Degradado para que el texto se lea.
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 220,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 90,
            bottom: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.asset(kLunaImage, width: 28),
                    const SizedBox(width: 6),
                    Text('Luna eligió para ti',
                        style: ThemeTextStyles.labelMedium(context)
                            .copyWith(color: Colors.white70)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(widget.video.title,
                    style: ThemeTextStyles.titleMedium(context).copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Desliza hacia arriba para el siguiente',
                    style: ThemeTextStyles.labelSmall(context)
                        .copyWith(color: Colors.white60)),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 60,
            child: Column(
              children: [
                _SideButton(
                  icon: Icons.thumb_up_rounded,
                  label: 'Me hizo reír',
                  selected: _vote == true,
                  onTap: () => _vote_(true),
                ),
                const SizedBox(height: 18),
                _SideButton(
                  icon: Icons.thumb_down_rounded,
                  label: 'No tanto',
                  selected: _vote == false,
                  onTap: () => _vote_(false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SideButton(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor:
                  selected ? AppColors.primaryButtonFill : Colors.white24,
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 4),
            Text(label,
                style: ThemeTextStyles.labelSmall(context)
                    .copyWith(color: Colors.white)),
          ],
        ),
      );
}

class _DoseDone extends StatelessWidget {
  const _DoseDone();

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.lunaTileButter,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(kLunaImage, width: 110),
                const SizedBox(height: 10),
                Text('¡Dosis completa!',
                    style: ThemeTextStyles.editorialHeadline(context,
                        fontSize: 30, color: AppColors.sunriseOnBackground)),
                const SizedBox(height: 8),
                Text(
                  'Lo dejamos aquí para que no se vuelva scroll infinito. Reírse un rato hace bien; quedarse horas, no tanto 🌿',
                  textAlign: TextAlign.center,
                  style: ThemeTextStyles.bodyMedium(context)
                      .copyWith(color: AppColors.sunriseOnBackground),
                ),
                const SizedBox(height: 20),
                LunaPrimaryButton(
                    label: 'Terminar',
                    onPressed: () => Navigator.of(context).maybePop()),
              ],
            ),
          ),
        ),
      );
}
