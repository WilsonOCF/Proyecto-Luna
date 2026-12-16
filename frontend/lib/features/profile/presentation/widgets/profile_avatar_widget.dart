import 'package:flutter/material.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/initials_avatar.dart';

class ProfileAvatarWidget extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? seed;

  const ProfileAvatarWidget({
    super.key,
    required this.name,
    required this.subtitle,
    this.seed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InitialsAvatar(diameter: 88.w, name: name, seed: seed),
        SizedBox(height: AppSpacing.spaceLg),
        Text(name, style: ThemeTextStyles.headlineSmall(context)),
        SizedBox(height: AppSpacing.spaceXs),
        Text(subtitle, style: ThemeTextStyles.bodySmall(context)),
        SizedBox(height: AppSpacing.sectionSpacingSm),
      ],
    );
  }
}

/// Tarjeta de cuenta compacta (como en el mockup): avatar, nombre y estado.
/// A un invitado le invita a crear cuenta para desbloquear a Luna.
class ProfileAccountCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? seed;
  final bool isGuest;

  const ProfileAccountCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.seed,
    this.isGuest = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LunaCard(
          padding: EdgeInsets.all(AppSpacing.spaceLg),
          child: Row(
            children: [
              InitialsAvatar(diameter: 56.w, name: name, seed: seed),
              SizedBox(width: AppSpacing.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: ThemeTextStyles.titleMedium(context)),
                    Text(subtitle, style: ThemeTextStyles.bodySmall(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (isGuest) ...[
          SizedBox(height: AppSpacing.spaceSm),
          LunaPrimaryButton(
            label: 'Crear cuenta y hacer planes',
            onPressed: () => context.go(AppRoutes.registerScreen),
          ),
        ],
      ],
    );
  }
}
