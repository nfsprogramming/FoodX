import 'package:flutter/material.dart';

import '../../core/storage/persistence_service.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/theme/motion.dart';
import '../../design_system/components/buttons/foodx_button.dart';
import '../../design_system/components/sheets/auth_bottom_sheet.dart';
import '../home/main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  final int _totalPages = 3;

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

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: FoodXMotion.medium,
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _skip() {
    _finishOnboarding();
  }

  void _finishOnboarding() {
    _showLocationBottomSheet();
  }

  void _showLocationBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _LocationPermissionSheet(),
    ).then((_) {
      _showAuthBottomSheet();
    });
  }

  void _showAuthBottomSheet() {
    AuthBottomSheet.show(
      context,
      onAuthComplete: _navigateToMain,
      onGuestContinue: _navigateToMain,
      showGuestOption: true,
    );
  }

  void _navigateToMain() {
    PersistenceService.setFirstLaunchCompleted();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const MainScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: FoodXMotion.medium,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? FoodXColors.obsidian : FoodXColors.white;
    final fgColor = isDark ? FoodXColors.white : FoodXColors.obsidian;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Pages
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              _buildPage01Discover(isDark),
              _buildPage02Order(isDark),
              _buildPage03Move(isDark),
            ],
          ),

          // Header (Skip button)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FoodXDimens.xl,
                vertical: FoodXDimens.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_currentPage < 2)
                    GestureDetector(
                      onTap: _skip,
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedOpacity(
                        opacity: 1.0,
                        duration: FoodXMotion.fast,
                        child: Text(
                          'Skip',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: fgColor.withAlpha(150),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Bottom Controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.only(
                left: FoodXDimens.xl,
                right: FoodXDimens.xl,
                top: FoodXDimens.lg,
                bottom: FoodXDimens.xxl, // Account for safe area roughly
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    bgColor,
                    bgColor.withAlpha(200),
                    bgColor.withAlpha(0),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Custom Pagination
                    Row(
                      children: List.generate(
                        _totalPages,
                        (index) => _buildDot(index, fgColor),
                      ),
                    ),

                    // CTA
                    AnimatedSwitcher(
                      duration: FoodXMotion.fast,
                      child: FoodXButton(
                        key: ValueKey(_currentPage),
                        text: _currentPage == 2 ? 'Get Started' : 'Continue',
                        onPressed: _nextPage,
                        width: 150,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index, Color fgColor) {
    final isActive = _currentPage == index;
    return AnimatedContainer(
      duration: FoodXMotion.fast,
      margin: const EdgeInsets.only(right: 8),
      height: 6,
      width: isActive ? 24 : 6,
      decoration: BoxDecoration(
        color: isActive ? FoodXColors.flame : fgColor.withAlpha(50),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildPage01Discover(bool isDark) {
    return _BaseOnboardingPage(
      themeWord: 'DISCOVER',
      headline: 'Find something worth craving.',
      description:
          'Discover restaurants, dishes and hidden favourites around you.',
      visualArea: Stack(
        alignment: Alignment.center,
        children: [
          // Simulated large hero food composition
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  FoodXColors.tangerine.withAlpha(50),
                  FoodXColors.flame.withAlpha(20),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          const Icon(Icons.ramen_dining, size: 140, color: FoodXColors.flame),
          // Floating elements
          Positioned(
            top: 20,
            right: 20,
            child: _buildFloatingBadge('⭐ 4.9', isDark),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            child: _buildFloatingBadge('📍 Near you', isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildPage02Order(bool isDark) {
    return _BaseOnboardingPage(
      themeWord: 'ORDER',
      headline: 'Your next meal is a few taps away.',
      description: 'Build your order, customise every bite and checkout without the friction.',
      visualArea: Stack(
        alignment: Alignment.center,
        children: [
          // Simulated layered ordering composition
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                colors: [
                  FoodXColors.mint.withAlpha(50),
                  Colors.teal.withAlpha(20),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
          ),
          const Icon(
            Icons.shopping_bag_outlined,
            size: 120,
            color: FoodXColors.mint,
          ),
          Positioned(
            bottom: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: isDark ? FoodXColors.obsidian : FoodXColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '\$24.50',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: FoodXColors.black,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage03Move(bool isDark) {
    return _BaseOnboardingPage(
      themeWord: 'MOVE',
      headline: 'Know when it arrives.',
      description: 'Follow your order from kitchen to doorstep with live delivery updates.',
      visualArea: Stack(
        alignment: Alignment.center,
        children: [
          // Simulated delivery map composition
          Container(
            width: double.infinity,
            height: 320,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              color: isDark
                  ? FoodXColors.cloud.withAlpha(10)
                  : FoodXColors.cloud,
            ),
            child: CustomPaint(painter: _RouteLinePainter()),
          ),
          const Positioned(
            top: 40,
            right: 60,
            child: Icon(
              Icons.storefront,
              size: 32,
              color: FoodXColors.textSecondary,
            ),
          ),
          Positioned(
            bottom: 60,
            left: 60,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: FoodXColors.flame,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.directions_bike, color: Colors.white),
            ),
          ),
          Positioned(
            top: 20,
            child: _buildFloatingBadge('Arriving in 12 mins', isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBadge(String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? FoodXColors.obsidian : FoodXColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _BaseOnboardingPage extends StatelessWidget {
  final String themeWord;
  final String headline;
  final String description;
  final Widget visualArea;

  const _BaseOnboardingPage({
    required this.themeWord,
    required this.headline,
    required this.description,
    required this.visualArea,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dynamic spacing based on screen height
              SizedBox(height: constraints.maxHeight * 0.15),

              // Text Content
              Text(
                themeWord,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: FoodXColors.flame,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: FoodXDimens.md),
              Text(
                headline,
                style: Theme.of(context).textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w800, height: 1.1),
              ),
              const SizedBox(height: FoodXDimens.md),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: FoodXColors.textSecondary),
              ),

              const Spacer(),

              // Visual Area
              Center(child: visualArea),

              const Spacer(flex: 2),
            ],
          ),
        );
      },
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = FoodXColors.flame.withAlpha(100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = FoodXColors.flame
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width - 60 + 16, 40 + 16)
      ..quadraticBezierTo(
        size.width / 2,
        size.height / 2,
        60 + 24,
        size.height - 60 + 24,
      );

    canvas.drawPath(path, paint);

    // Active path (simulated)
    final activePath = Path()
      ..moveTo(60 + 24, size.height - 60 + 24)
      ..lineTo(
        60 + 34,
        size.height - 60 + 14,
      ); // Just a tiny stub to show rider direction

    canvas.drawPath(activePath, activePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------
// LOCATION PERMISSION SHEET
// ---------------------------------------------------------
class _LocationPermissionSheet extends StatelessWidget {
  const _LocationPermissionSheet();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.only(
        left: FoodXDimens.xl,
        right: FoodXDimens.xl,
        top: FoodXDimens.xl,
        bottom: FoodXDimens.xxl,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: FoodXDimens.xl),
                decoration: BoxDecoration(
                  color: isDark
                      ? FoodXColors.cloud.withAlpha(50)
                      : FoodXColors.cloud,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FoodXColors.tangerine.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on,
                color: FoodXColors.flame,
                size: 32,
              ),
            ),
            const SizedBox(height: FoodXDimens.lg),
            Text(
              'Find great food near you.',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: FoodXDimens.sm),
            Text(
              'Use your location to discover nearby restaurants and get accurate delivery estimates.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
            const SizedBox(height: FoodXDimens.xxl),
            FoodXButton(
              text: 'Use my location',
              onPressed: () {
                // Here we would request actual platform permission.
                // For now, we pop the sheet and continue.
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: FoodXDimens.md),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Not now',
                  style: TextStyle(
                    color: FoodXColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// End of OnboardingScreen
