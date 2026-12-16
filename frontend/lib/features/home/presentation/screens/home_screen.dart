import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/models/mood_type.dart';
import 'package:lueur/core/navigation/app_bottom_nav_bar.dart';
import 'package:lueur/core/widgets/offline_snackbar.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_state.dart';
import 'package:lueur/features/home/presentation/cubit/mood_cubit.dart';
import 'package:lueur/features/home/presentation/cubit/mood_state.dart';
import 'package:lueur/features/home/presentation/widgets/home_header.dart';
import 'package:lueur/features/luna/presentation/cubit/luna_cubits.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_hero.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_home_section.dart';
import 'package:lueur/features/luna/presentation/widgets/luna_ui.dart';
import 'package:lueur/l10n/app_localizations.dart';

/// Inicio de Luna 2.0 (como en el mockup): Luna al centro, lo que recuerda,
/// cómo te sientes, hablar con ella, sus sugerencias y un plan para ti.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _displayName(BuildContext context, AuthState state) =>
      state is AuthAuthenticated
          ? state.user.displayName
          : AppLocalizations.of(context)!.profileFallbackName;

  static String? _userSeed(AuthState state) =>
      state is AuthAuthenticated ? state.user.id : null;

  @override
  Widget build(BuildContext context) {
    final authCubit = sl<AuthCubit>();

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<MoodCubit>()),
        BlocProvider.value(value: authCubit),
        BlocProvider(
          create: (_) {
            final cubit = sl<LunaHomeCubit>();
            if (lunaAvailable()) cubit.load();
            return cubit;
          },
        ),
      ],
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) => _HomeScreenBody(
          userName: _displayName(context, state),
          userSeed: _userSeed(state),
        ),
      ),
    );
  }
}

class _HomeScreenBody extends StatelessWidget {
  const _HomeScreenBody({required this.userName, this.userSeed});

  final String userName;
  final String? userSeed;

  @override
  Widget build(BuildContext context) {
    final pad = AppSpacing.horizontalPaddingLg;
    return BlocListener<MoodCubit, MoodState>(
      listenWhen: (previous, current) =>
          current is MoodError && current.offline,
      listener: (context, state) => showOfflineSnackBar(context),
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<LunaHomeCubit>().load(),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              pad,
              AppSpacing.topPaddingSafeArea,
              pad,
              MediaQuery.of(context).padding.bottom +
                  kBottomNavBarContentHeight +
                  AppSpacing.sectionSpacingSm,
            ),
            children: [
              HomeHeader(userName: userName, userSeed: userSeed),
              SizedBox(height: AppSpacing.spaceMd),
              const GuestModeBanner(),
              LunaHeroCard(userName: userName),
              const SizedBox(height: 8),
              const LunaHomeSection(),
              const LunaSectionTitle('¿Cómo te sientes ahora?'),
              const LunaMoodQuickRow(),
              SizedBox(height: AppSpacing.spaceMd),
              LunaPrimaryButton(
                label: 'Hablar con Luna',
                onPressed: () =>
                    LunaMoodQuickRow.openChat(context, MoodType.neutral),
              ),
              const LunaHomeSection(top: false),
            ],
          ),
        ),
      ),
    );
  }
}
