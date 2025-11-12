import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/strings.dart';

class OnboardingPage1 extends StatefulWidget {
  const OnboardingPage1({super.key});

  @override
  State<OnboardingPage1> createState() => _OnboardingPage1State();
}

class _OnboardingPage1State extends State<OnboardingPage1>
    with TickerProviderStateMixin {
  late AnimationController _illustrationController;
  late AnimationController _textController;
  late AnimationController _waterPulseController;
  late AnimationController _rippleController;
  late AnimationController _dropController;

  late Animation<double> _illustrationAnimation;
  late Animation<double> _titleAnimation;
  late Animation<double> _descriptionAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
  }

  void _initializeAnimations() {
    // Illustration animation
    _illustrationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _illustrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _illustrationController,
        curve: Curves.easeOut,
      ),
    );

    // Text animations
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _titleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _descriptionAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    // Water pulse animation
    _waterPulseController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    // Ripple animation
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    // Water drop animation
    _dropController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();
  }

  void _startAnimations() {
    _illustrationController.forward();
    _textController.forward();
  }

  @override
  void dispose() {
    _illustrationController.dispose();
    _textController.dispose();
    _waterPulseController.dispose();
    _rippleController.dispose();
    _dropController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated Illustration
          AnimatedBuilder(
            animation: _illustrationAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _illustrationAnimation.value,
                child: Transform.translate(
                  offset: Offset(
                    0,
                    50 * (1 - _illustrationAnimation.value),
                  ),
                  child: Opacity(
                    opacity: _illustrationAnimation.value,
                    child: _buildWaterDropIllustration(),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 40),

          // Title with animation
          FadeTransition(
            opacity: _titleAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(_titleAnimation),
              child: const Text(
                AppStrings.onboarding1Title,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          const SizedBox(height: 15),

          // Description with animation
          FadeTransition(
            opacity: _descriptionAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(_descriptionAnimation),
              child: const Text(
                AppStrings.onboarding1Description,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterDropIllustration() {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ripple effects
          AnimatedBuilder(
            animation: _rippleController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(3, (index) {
                  double delay = index * 0.33;
                  double animValue = (_rippleController.value - delay) % 1.0;

                  return Opacity(
                    opacity: 1.0 - animValue,
                    child: Container(
                      width: 100 + (150 * animValue),
                      height: 100 + (150 * animValue),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Background gradient circle
          AnimatedBuilder(
            animation: _waterPulseController,
            builder: (context, child) {
              double scale = 1.0 + (_waterPulseController.value * 0.05);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.waterGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withOpacity(0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Sound wave bars
          AnimatedBuilder(
            animation: _dropController,
            builder: (context, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  double delay = index * 0.15;
                  double animValue = (_dropController.value - delay) % 1.0;
                  double height = 20 + (40 * (1 - (animValue - 0.5).abs() * 2));

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 6,
                    height: height,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              );
            },
          ),

          // Splash particles
          AnimatedBuilder(
            animation: _dropController,
            builder: (context, child) {
              return Stack(
                children: List.generate(4, (index) {
                  double angle = (index * 90) * 3.14159 / 180;
                  double delay = index * 0.25;
                  double animValue = (_dropController.value - delay) % 1.0;

                  double distance = 60 * animValue;
                  double x = distance * (index % 2 == 0 ? 1 : -1);
                  double y = distance * (index < 2 ? -1 : 1);

                  return Transform.translate(
                    offset: Offset(x, y),
                    child: Opacity(
                      opacity: 1.0 - animValue,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Dripping effect
          AnimatedBuilder(
            animation: _dropController,
            builder: (context, child) {
              return Stack(
                children: List.generate(3, (index) {
                  double delay = index * 0.33;
                  double animValue = (_dropController.value - delay) % 1.0;

                  return Positioned(
                    bottom: 50 - (100 * animValue),
                    left: 120 + (index * 5.0),
                    child: Opacity(
                      opacity: animValue < 0.9 ? 1.0 : 1.0 - ((animValue - 0.9) / 0.1),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Main water drop
          AnimatedBuilder(
            animation: _dropController,
            builder: (context, child) {
              double floatOffset = 15 * _waterPulseController.value;
              return Transform.translate(
                offset: Offset(0, floatOffset - 7.5),
                child: const Text(
                  '💧',
                  style: TextStyle(fontSize: 100),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}