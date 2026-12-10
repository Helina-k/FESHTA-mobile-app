import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      title: 'Create Unforgettable Moments',
      subtitle:
          'Plan weddings, birthdays, graduations, and other special occasions.',
      icon: Icons.auto_awesome_outlined,
    ),
    (
      title: 'Transparent Budgeting in ETB',
      subtitle:
          'Select catering, florals, entertainment, and venues with real-time cost estimates.',
      icon: Icons.account_balance_wallet_outlined,
    ),
    (
      title: 'Dedicated Concierge Team',
      subtitle:
          'Stay connected with our internal operations specialists from inquiry to final toast.',
      icon: Icons.support_agent_outlined,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepCharcoal,
      body: Stack(
        children: [
          // Editorial gradient backdrop
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.deepCharcoal.withOpacity(0.85),
                  AppColors.charcoal.withOpacity(0.65),
                  AppColors.deepCharcoal,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'FESHTA',
                        style: AppTypography.label(color: AppColors.warmIvory)
                            .copyWith(letterSpacing: 2.5),
                      ),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: Text(
                          'Skip',
                          style:
                              AppTypography.label(color: AppColors.warmIvory),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.champagneGold.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      AppColors.champagneGold.withOpacity(0.5),
                                ),
                              ),
                              child: Icon(
                                slide.icon,
                                size: 34,
                                color: AppColors.champagneGold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              slide.title,
                              style: AppTypography.heading1(
                                color: AppColors.white,
                              ).copyWith(fontSize: 28),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              slide.subtitle,
                              style: AppTypography.bodyMedium(
                                color: AppColors.warmIvory.withOpacity(0.85),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          _slides.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 6),
                            width: _page == i ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _page == i
                                  ? AppColors.champagneGold
                                  : AppColors.warmIvory.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warmIvory,
                          foregroundColor: AppColors.charcoal,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        onPressed: _next,
                        icon: Text(
                          _page == _slides.length - 1 ? 'Get Started' : 'Next',
                        ),
                        label: const Icon(Icons.arrow_forward, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
