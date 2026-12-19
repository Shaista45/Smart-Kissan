import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_provider.dart';
import '../authentication/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_OnboardingSlideData> _buildSlides(AppLocalizations l10n) {
    return [
      _OnboardingSlideData(
        type: _OnboardingSlideType.detect,
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
      ),
      _OnboardingSlideData(
        type: _OnboardingSlideType.library,
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
      ),
      _OnboardingSlideData(
        type: _OnboardingSlideType.stores,
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isUrdu = context.watch<LocaleProvider>().isUrdu;
    final slides = _buildSlides(l10n);
    final bool isLastPage = _currentPage == slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // Top Bar with subtle Skip pill
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: AppColors.primaryOlive.withValues(alpha: 0.14),
                    ),
                  ),
                  child: InkWell(
                    onTap: _navigateToLogin,
                    customBorder: const StadiumBorder(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: isUrdu ? 6 : 8,
                      ),
                      child: Text(
                        l10n.skip,
                        style: (theme.textTheme.labelLarge ?? const TextStyle())
                            .copyWith(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              fontWeight: isUrdu
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              height: isUrdu ? 1.85 : 1.2,
                            ),
                      ),
                    ),
                  ),
                ),
              ),

              // Swipable Carousel
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = slides[index];
                    final bool isActive = _currentPage == index;

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedScale(
                                  scale: isActive ? 1.0 : 0.92,
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                  child: AnimatedOpacity(
                                    opacity: isActive ? 1.0 : 0.65,
                                    duration: const Duration(milliseconds: 280),
                                    child: _OnboardingIllustration(
                                      type: slide.type,
                                    ),
                                  ),
                                ),
                                SizedBox(height: isUrdu ? 28 : 34),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    slide.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style:
                                        (theme.textTheme.headlineSmall ??
                                                const TextStyle())
                                            .copyWith(
                                              fontSize: isUrdu ? 21 : 24,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: isUrdu
                                                  ? 0
                                                  : -0.5,
                                              color: AppColors.textDark,
                                              height: isUrdu ? 1.95 : 1.25,
                                            ),
                                  ),
                                ),
                                SizedBox(height: isUrdu ? 10 : 14),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32.0,
                                  ),
                                  child: Text(
                                    slide.description,
                                    textAlign: TextAlign.center,
                                    style:
                                        (theme.textTheme.bodyMedium ??
                                                const TextStyle())
                                            .copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                              color: AppColors.textMuted,
                                              height: isUrdu ? 2.0 : 1.5,
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Smooth Animated Pagination Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(slides.length, (index) {
                  final bool isSelected = _currentPage == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4.5),
                    width: isSelected ? 28.0 : 8.0,
                    height: 8.0,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryOlive
                          : AppColors.primaryOlive.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: isSelected
                          ? null
                          : Border.all(
                              color: AppColors.primaryOlive.withValues(
                                alpha: 0.25,
                              ),
                            ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),

              // Primary CTA Pill (Next / Get Started)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textDark.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: isUrdu ? 62 : 56),
                    child: ElevatedButton(
                      onPressed: () {
                        if (!isLastPage) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                          );
                        } else {
                          _navigateToLogin();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textDark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: isUrdu ? 12 : 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          isLastPage ? l10n.getStarted : l10n.next,
                          key: ValueKey<bool>(isLastPage),
                          style:
                              (theme.textTheme.labelLarge ?? const TextStyle())
                                  .copyWith(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: isUrdu
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    height: isUrdu ? 1.9 : 1.2,
                                  ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

enum _OnboardingSlideType { detect, library, stores }

class _OnboardingSlideData {
  final _OnboardingSlideType type;
  final String title;
  final String description;

  const _OnboardingSlideData({
    required this.type,
    required this.title,
    required this.description,
  });
}

class _OnboardingIllustration extends StatelessWidget {
  final _OnboardingSlideType type;

  const _OnboardingIllustration({required this.type});

  @override
  Widget build(BuildContext context) {
    final _EmblemSpec spec = switch (type) {
      _OnboardingSlideType.detect => const _EmblemSpec(
        mainIcon: Icons.document_scanner_rounded,
        mainColor: AppColors.primaryOlive,
        ringColor: AppColors.primaryOlive,
        topBadgeIcon: Icons.eco_rounded,
        topBadgeColor: AppColors.primaryOlive,
        bottomBadgeIcon: Icons.auto_awesome_rounded,
        bottomBadgeColor: AppColors.warmOrange,
      ),
      _OnboardingSlideType.library => const _EmblemSpec(
        mainIcon: Icons.menu_book_rounded,
        mainColor: AppColors.warmOrange,
        ringColor: AppColors.warmOrange,
        topBadgeIcon: Icons.verified_rounded,
        topBadgeColor: AppColors.primaryOlive,
        bottomBadgeIcon: Icons.shield_outlined,
        bottomBadgeColor: AppColors.warmOrange,
      ),
      _OnboardingSlideType.stores => const _EmblemSpec(
        mainIcon: Icons.storefront_rounded,
        mainColor: AppColors.primaryOlive,
        ringColor: AppColors.slateSky,
        topBadgeIcon: Icons.location_on_rounded,
        topBadgeColor: AppColors.warmOrange,
        bottomBadgeIcon: Icons.notifications_active_rounded,
        bottomBadgeColor: AppColors.slateSky,
      ),
    };

    return SizedBox(
      width: 232,
      height: 232,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Outer subtle concentric ring with soft radial gradient & shadow
          Container(
            width: 224,
            height: 224,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFFFDF7),
                  AppColors.creamWheat.withValues(alpha: 0.45),
                ],
              ),
              border: Border.all(
                color: spec.ringColor.withValues(alpha: 0.16),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryOlive.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),

          // Inner delicate olive-tinted ring
          Container(
            width: 174,
            height: 174,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.creamWheat.withValues(alpha: 0.34),
              border: Border.all(
                color: AppColors.primaryOlive.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
          ),

          // Crisp central rounded badge
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: spec.mainColor.withValues(alpha: 0.18),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: spec.mainColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(spec.mainIcon, size: 38, color: spec.mainColor),
              ),
            ),
          ),

          // Top trailing micro-badge
          Positioned(
            top: 26,
            right: 26,
            child: _FloatingMicroBadge(
              icon: spec.topBadgeIcon,
              iconColor: spec.topBadgeColor,
              size: 42,
              iconSize: 20,
            ),
          ),

          // Bottom leading micro-badge
          Positioned(
            bottom: 28,
            left: 26,
            child: _FloatingMicroBadge(
              icon: spec.bottomBadgeIcon,
              iconColor: spec.bottomBadgeColor,
              size: 38,
              iconSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingMicroBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final double size;
  final double iconSize;

  const _FloatingMicroBadge({
    required this.icon,
    required this.iconColor,
    required this.size,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: iconColor.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
  }
}

class _EmblemSpec {
  final IconData mainIcon;
  final Color mainColor;
  final Color ringColor;
  final IconData topBadgeIcon;
  final Color topBadgeColor;
  final IconData bottomBadgeIcon;
  final Color bottomBadgeColor;

  const _EmblemSpec({
    required this.mainIcon,
    required this.mainColor,
    required this.ringColor,
    required this.topBadgeIcon,
    required this.topBadgeColor,
    required this.bottomBadgeIcon,
    required this.bottomBadgeColor,
  });
}
