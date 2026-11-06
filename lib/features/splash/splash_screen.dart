import 'package:flutter/material.dart';

import '../../core/storage/persistence_service.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/motion.dart';
import '../home/main_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _revealController;
  late AnimationController _energyController;
  late AnimationController _exitController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _exitScaleAnimation;
  late Animation<double> _exitOpacityAnimation;
  late Animation<Offset> _exitSlideAnimation;

  bool _isFirstLaunch = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initialize();
  }

  void _setupAnimations() {
    // 1. Reveal Animation
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _revealController, curve: FoodXMotion.spring),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _revealController, curve: Curves.easeOut),
    );

    // 2. Energy Animation (Subtle glow/movement)
    _energyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // 3. Exit Animation
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _exitScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeIn));

    _exitOpacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeIn));

    _exitSlideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.05),
    ).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeIn));
  }

  Future<void> _initialize() async {
    // Start reveal immediately
    _revealController.forward();

    // Do our checks while animating
    final isFirst = await PersistenceService.isFirstLaunch();

    // Ensure the splash is visible for at least 1-1.5 seconds total to allow the cinematic feel
    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      setState(() {
        _isFirstLaunch = isFirst;
      });
      _transitionOut();
    }
  }

  void _transitionOut() {
    _exitController.forward().then((_) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                _isFirstLaunch ? const OnboardingScreen() : const MainScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: FoodXMotion.medium,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    _energyController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Pure black background for premium cinematic feel
    return Scaffold(
      backgroundColor: FoodXColors.obsidian,
      body: Center(
        child: SlideTransition(
          position: _exitSlideAnimation,
          child: FadeTransition(
            opacity: _exitOpacityAnimation,
            child: ScaleTransition(
              scale: _exitScaleAnimation,
              child: AnimatedBuilder(
                animation: _energyController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Energy Glow
                      FadeTransition(
                        opacity: _opacityAnimation,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: FoodXColors.champagneGold.withAlpha(
                                  (40 + (_energyController.value * 30)).toInt(),
                                ),
                                blurRadius: 50 + (_energyController.value * 30),
                                spreadRadius: 15,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Logo Mark
                      FadeTransition(
                        opacity: _opacityAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.fastfood,
                                color: FoodXColors.champagneGold,
                                size: 48,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'FOODX ',
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(
                                      color: FoodXColors.white,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1,
                                    ),
                              ),
                              FadeTransition(
                                opacity: _energyController,
                                child: Text(
                                  'ELITE X',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(
                                        color: FoodXColors.champagneGold,
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 2,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
