import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/preferences/auth_prefs.dart';
import 'package:lueur/core/preferences/onboarding_prefs.dart';
import 'package:lueur/core/routing/app_routes.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lueur/features/auth/presentation/cubit/auth_state.dart';
import 'package:lueur/features/onboarding/presentation/constants/onboarding_constants.dart';
import 'package:lueur/features/onboarding/presentation/widgets/onboarding_nav_button.dart';
import 'package:lueur/features/onboarding/presentation/widgets/onboarding_page_view.dart';
import 'package:lueur/features/onboarding/presentation/widgets/onboarding_skip_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _isLastPage(BuildContext context) =>
      _currentPage == OnboardingConstants.pages(context).length - 1;

  Future<void> _finishOnboarding() async {
    await OnboardingPrefs.markSeen();
    if (!mounted) return;
    // Already signed in (a new account sent here after auth) — attribute the
    // completion to that account now and continue Home instead of Login.
    // Read via sl since this route has no AuthCubit provider.
    final authState = sl<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      await OnboardingPrefs.hasSeen(authState.user.id);
      if (!mounted) return;
      context.go(AppRoutes.home);
      return;
    }
    // Same rule as Splash: a device that never authenticated has no account
    // to log into yet, so send it to Register.
    final hasEverAuthenticated = await AuthPrefs.hasEverAuthenticated();
    if (!mounted) return;
    context.go(
      hasEverAuthenticated ? AppRoutes.loginScreen : AppRoutes.registerScreen,
    );
  }

  void _onNextPressed() {
    if (_isLastPage(context)) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: OnboardingConstants.pageTransitionDuration,
      curve: OnboardingConstants.pageTransitionCurve,
    );
  }

  void _onBackPressed() {
    if (_currentPage == 0) return;
    _pageController.previousPage(
      duration: OnboardingConstants.pageTransitionDuration,
      curve: OnboardingConstants.pageTransitionCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentData = OnboardingConstants.pages(context)[_currentPage];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: OnboardingConstants.pages(context).length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) {
                return OnboardingPageView(
                  data: OnboardingConstants.pages(context)[index],
                  index: index,
                  pageController: _pageController,
                );
              },
            ),
            Positioned(
              left: OnboardingConstants.navRowHorizontalPadding,
              right: OnboardingConstants.navRowHorizontalPadding,
              bottom: OnboardingConstants.navRowBottomPadding,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      OnboardingNavButton(
                        onPressed: _onBackPressed,
                        icon: Icons.arrow_back_rounded,
                        color: currentData.circleColor.withValues(alpha: 0.5),
                        enabled: _currentPage > 0,
                      ),
                      const SizedBox(width: OnboardingConstants.navArrowGap),
                      OnboardingNavButton(
                        onPressed: _onNextPressed,
                        icon: _isLastPage(context)
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: currentData.circleColor,
                      ),
                    ],
                  ),
                  if (!_isLastPage(context))
                    OnboardingSkipButton(onPressed: _finishOnboarding)
                  else
                    const SizedBox(
                        width: OnboardingConstants.navArrowButtonSize),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
