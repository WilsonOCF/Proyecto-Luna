import 'package:lueur/core/auth/guest_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/constants/app_sizes.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/bouncy_tap.dart';
import 'package:lueur/core/widgets/initials_avatar.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_state.dart';
import 'package:lueur/features/luna/domain/entities/luna_entities.dart';

/// Imagen de Luna (el gatito lila de la app).
const String kLunaImage = 'assets/images/luna_splash.png';

/// Ilustración propia con el estilo de assets/illustrations
/// (pastel, contorno fino, mejillas rosadas). Ver assets/kawaii/.
class Kawaii extends StatelessWidget {
  final String name;
  final double size;
  const Kawaii(this.name, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/kawaii/${name.isEmpty ? 'calm' : name}.svg',
        width: size,
        height: size,
      );
}

/// Metadatos visuales de cada necesidad.
class NeedMeta {
  final LunaNeed need;
  final String title;
  final String subtitle;
  final String illustration;
  final Color color;
  const NeedMeta(
      this.need, this.title, this.subtitle, this.illustration, this.color);
}

const needMetas = [
  NeedMeta(LunaNeed.calm, 'Calmarme', 'Respirar · sonidos', 'calm',
      AppColors.lunaTilePeach),
  NeedMeta(LunaNeed.laugh, 'Reírme', 'Videos cortos', 'laugh',
      AppColors.lunaTileButter),
  NeedMeta(LunaNeed.distract, 'Distraerme', 'Dibujo · juegos con Luna',
      'puzzle', AppColors.lunaTileLilac),
  NeedMeta(LunaNeed.sleep, 'Dormir', 'Sonidos · historias', 'moon',
      AppColors.lunaTileSky),
  NeedMeta(LunaNeed.focus, 'Concentrarme', 'Lo-fi · Spotify', 'focus',
      AppColors.lunaTileSage),
  NeedMeta(LunaNeed.energy, 'Soltar energía', 'Moverte · estirar', 'bolt',
      AppColors.lunaTileRose),
];

NeedMeta needMeta(LunaNeed need) => needMetas.firstWhere((m) => m.need == need);

/// Metadatos visuales de cada tipo de plan.
class PlanKindMeta {
  final PlanKind kind;
  final String label;
  final String illustration;
  final Color color;
  final String whatHint;
  final String whereHint;
  const PlanKindMeta(this.kind, this.label, this.illustration, this.color,
      this.whatHint, this.whereHint);
}

const planKindMetas = [
  PlanKindMeta(PlanKind.cine, 'Cine', 'popcorn', AppColors.lunaTilePeach,
      'Ej.: ir a ver una película', 'Ej.: cine del centro comercial'),
  PlanKindMeta(PlanKind.teatro, 'Teatro', 'mask', AppColors.lunaTileRose,
      'Ej.: ver una obra de teatro', 'Ej.: Teatro Municipal'),
  PlanKindMeta(PlanKind.estudio, 'Estudio', 'book', AppColors.lunaTileSky,
      'Ej.: estudiar cálculo juntos', 'Ej.: biblioteca central'),
  PlanKindMeta(
      PlanKind.aire_libre,
      'Aire libre',
      'mountain',
      AppColors.lunaTileSage,
      'Ej.: caminata al atardecer',
      'Ej.: parque principal'),
  PlanKindMeta(PlanKind.comida, 'Comida', 'pizza', AppColors.lunaTileButter,
      'Ej.: probar una pizzería nueva', 'Ej.: plaza de comidas'),
  PlanKindMeta(PlanKind.musica, 'Música', 'note', AppColors.lunaTileLilac,
      'Ej.: ir a un concierto', 'Ej.: auditorio del campus'),
  PlanKindMeta(PlanKind.deportes, 'Deportes', 'ball', AppColors.lunaTileMint,
      'Ej.: partido de fútbol 5', 'Ej.: cancha del parque'),
  PlanKindMeta(PlanKind.juegos, 'Juegos', 'dice', AppColors.lunaTileApricot,
      'Ej.: tarde de juegos de mesa', 'Ej.: café de juegos'),
];

PlanKindMeta planKindMeta(PlanKind kind) =>
    planKindMetas.firstWhere((m) => m.kind == kind);

/// Tarjeta base con el estilo de la app.
class LunaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  const LunaCard(
      {super.key, required this.child, this.padding, this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(AppSpacing.spaceLg),
      decoration: BoxDecoration(
        color: color ?? context.extra.cardBackgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
        border:
            Border.all(color: context.extra.borderColor ?? Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: (context.extra.primaryColor ?? AppColors.primary)
                .withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
    return onTap == null
        ? card
        : BouncyTap(onTap: onTap, pressedScale: 0.98, child: card);
  }
}

/// Etiqueta pequeña tipo "✨ Luna se acordó".
class LunaTag extends StatelessWidget {
  final String text;
  final IconData icon;
  const LunaTag(this.text, {super.key, this.icon = Icons.auto_awesome_rounded});

  @override
  Widget build(BuildContext context) {
    final primary = context.extra.primaryColor ?? AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusCircle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: primary),
          const SizedBox(width: 4),
          Text(text,
              style: ThemeTextStyles.labelSmall(context)
                  .copyWith(color: primary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Título de pestaña en DM Serif itálica (como la app).
class LunaScreenTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const LunaScreenTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
            top: AppSpacing.topPaddingSafeArea, bottom: AppSpacing.spaceMd),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: ThemeTextStyles.editorialHeadline(context,
                    fontSize: 28, color: context.extra.primaryColor),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class LunaSectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const LunaSectionTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
            top: AppSpacing.sectionSpacingSm, bottom: AppSpacing.spaceSm),
        child: Row(
          children: [
            Expanded(
                child: Text(text, style: ThemeTextStyles.titleMedium(context))),
            if (action != null)
              GestureDetector(
                onTap: onAction,
                child: Text(action!,
                    style: ThemeTextStyles.labelMedium(context)
                        .copyWith(color: context.extra.primaryColor)),
              ),
          ],
        ),
      );
}

/// Fila de sugerencia: ilustración + título + porqué + flecha.
class LunaSuggestionRow extends StatelessWidget {
  final String illustration;
  final Color background;
  final String title;
  final String subtitle;
  final Widget? badge;
  final VoidCallback onTap;
  const LunaSuggestionRow({
    super.key,
    required this.illustration,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.spaceSm),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                    color: background, borderRadius: BorderRadius.circular(16)),
                alignment: Alignment.center,
                child: Kawaii(illustration, size: 42),
              ),
              SizedBox(width: AppSpacing.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(title, style: ThemeTextStyles.titleSmall(context)),
                        if (badge != null) badge!,
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: ThemeTextStyles.bodySmall(context)
                            .copyWith(color: context.extra.secondaryTextColor)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: context.extra.primaryColor),
            ],
          ),
        ),
      );
}

class WorksBadge extends StatelessWidget {
  const WorksBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
            color: const Color(0xFFD8F0E3),
            borderRadius: BorderRadius.circular(99)),
        child: Text('✓ te funciona',
            style: ThemeTextStyles.labelSmall(context).copyWith(
                color: AppColors.lunaOk, fontWeight: FontWeight.w700)),
      );
}

/// Las 5 caritas de ánimo (las ilustraciones originales de la app).
const moodFaces = [
  ('sad', 'Muy mal'),
  ('anxious', 'Tenso'),
  ('neutral', 'Normal'),
  ('calm', 'Tranquilo'),
  ('happy', 'Bien'),
];

class MoodFacesRow extends StatelessWidget {
  final ValueChanged<int> onSelected; // 1..5
  const MoodFacesRow({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var i = 0; i < moodFaces.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: BouncyTap(
                  onTap: () => onSelected(i + 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: context.extra.cardBackgroundColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color:
                              context.extra.borderColor ?? Colors.transparent,
                          width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                            'assets/illustrations/${moodFaces[i].$1}.png',
                            width: 36,
                            height: 36),
                        const SizedBox(height: 4),
                        Text(
                          moodFaces[i].$2,
                          style: ThemeTextStyles.labelSmall(context).copyWith(
                              fontSize: 10,
                              color: context.extra.secondaryTextColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}

/// Pregunta "¿cómo te sientes?" en una hoja inferior. Devuelve 1..5 o null.
Future<int?> askMood(BuildContext context,
    {required String title, String subtitle = ''}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(kLunaImage, width: 72),
            const SizedBox(height: 6),
            Text(title,
                style: ThemeTextStyles.editorialHeadline(ctx, fontSize: 22),
                textAlign: TextAlign.center),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(subtitle,
                  style: ThemeTextStyles.bodySmall(ctx)
                      .copyWith(color: ctx.extra.secondaryTextColor),
                  textAlign: TextAlign.center),
            ],
            const SizedBox(height: 14),
            MoodFacesRow(onSelected: (v) => Navigator.of(ctx).pop(v)),
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Saltar')),
          ],
        ),
      ),
    ),
  );
}

/// Si es invitado muestra una invitación a crear cuenta en vez de [child].
class LunaAuthGate extends StatelessWidget {
  final Widget child;
  final String message;

  /// true: el invitado con sesión también puede usarlo (solo Planes lo bloquea).
  final bool allowGuests;
  const LunaAuthGate({
    super.key,
    required this.child,
    required this.message,
    this.allowGuests = false,
  });

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
        bloc: sl<AuthCubit>(),
        builder: (context, state) {
          final blocked =
              state is AuthGuest && !(allowGuests && GuestSession.active);
          return blocked ? LunaGateCard(message: message) : child;
        },
      );
}

class LunaGateCard extends StatelessWidget {
  final String message;
  const LunaGateCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.horizontalPaddingLg),
          child: LunaCard(
            padding: EdgeInsets.all(AppSpacing.space2Xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(kLunaImage, width: 96),
                const SizedBox(height: 8),
                Text('Esto es para cuentas',
                    style: ThemeTextStyles.editorialHeadline(context,
                        fontSize: 22)),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: ThemeTextStyles.bodyMedium(context)
                      .copyWith(color: context.extra.secondaryTextColor),
                ),
                const SizedBox(height: 16),
                LunaPrimaryButton(
                    label: 'Crear cuenta gratis',
                    onPressed: () => context.go(AppRoutes.registerScreen)),
              ],
            ),
          ),
        ),
      );
}

class LunaPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  const LunaPrimaryButton(
      {super.key,
      required this.label,
      this.onPressed,
      this.icon,
      this.loading = false});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: AppSizes.buttonHeightMd,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: context.extra.primaryColor,
            foregroundColor: context.extra.onPrimaryTextColor ?? Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(AppSizes.borderRadiusCircle)),
          ),
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 6)
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ThemeTextStyles.labelLarge(context).copyWith(
                            color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
        ),
      );
}

class LunaErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const LunaErrorView(
      {super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(AppSpacing.space2Xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(kLunaImage, width: 80),
            const SizedBox(height: 8),
            Text('Luna no pudo cargar esto',
                style: ThemeTextStyles.titleMedium(context)),
            const SizedBox(height: 4),
            Text(message,
                textAlign: TextAlign.center,
                style: ThemeTextStyles.bodySmall(context)
                    .copyWith(color: context.extra.secondaryTextColor)),
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      );
}

/// Espacio inferior para que el contenido no quede bajo la barra flotante.
double lunaBottomInset(BuildContext context) =>
    MediaQuery.of(context).padding.bottom + 110;

/// Foto de perfil de la cabecera: abre Perfil (que ya no está en la barra).
class ProfileAvatarButton extends StatelessWidget {
  final double size;
  const ProfileAvatarButton({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
        bloc: sl<AuthCubit>(),
        builder: (context, state) {
          final user = state is AuthAuthenticated ? state.user : null;
          return Semantics(
            button: true,
            label: 'Abrir mi perfil',
            child: BouncyTap(
              onTap: () => context.push(AppRoutes.profile),
              child: InitialsAvatar(
                diameter: size,
                name: user?.displayName ?? 'Invitado',
                seed: user?.id,
              ),
            ),
          );
        },
      );
}

/// ¿Se puede usar a Luna? Con cuenta, o como invitado con sesión del backend.
bool lunaAvailable() {
  final s = sl<AuthCubit>().state;
  return s is AuthAuthenticated || (s is AuthGuest && GuestSession.active);
}

/// Aviso de modo invitado: qué se desbloquea al crear la cuenta.
class GuestModeBanner extends StatelessWidget {
  const GuestModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (sl<AuthCubit>().state is! AuthGuest) return const SizedBox.shrink();
    final primary = context.extra.primaryColor ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(Icons.person_outline_rounded, color: primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Estás probando Luna como invitado. Crea tu cuenta para guardar tu progreso y hacer planes con otras personas.',
                style: ThemeTextStyles.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.registerScreen),
              child: const Text('Crear cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
