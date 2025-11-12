import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/strings.dart';

class OnboardingPage2 extends StatefulWidget {
  const OnboardingPage2({super.key});

  @override
  State<OnboardingPage2> createState() => _OnboardingPage2State();
}

class _OnboardingPage2State extends State<OnboardingPage2>
    with TickerProviderStateMixin {
  late AnimationController _illustrationController;
  late AnimationController _textController;
  late AnimationController _pulseController;
  late AnimationController _brainWaveController;
  late AnimationController _checkmarkController;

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

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _brainWaveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 2000),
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
    _pulseController.dispose();
    _brainWaveController.dispose();
    _checkmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
                    child: _buildPsychometricIllustration(),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 40),

          FadeTransition(
            opacity: _titleAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(_titleAnimation),
              child: const Text(
                AppStrings.onboarding2Title,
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

          FadeTransition(
            opacity: _descriptionAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(_descriptionAnimation),
              child: const Text(
                AppStrings.onboarding2Description,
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

  Widget _buildPsychometricIllustration() {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background gradient
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              double scale = 1.0 + (_pulseController.value * 0.03);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.psychometricGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withOpacity(0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Brain waves
          AnimatedBuilder(
            animation: _brainWaveController,
            builder: (context, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  double delay = index * 0.2;
                  double animValue = (_brainWaveController.value - delay) % 1.0;
                  double height = 30 + (30 * (1 - (animValue - 0.5).abs() * 2));

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 3,
                    height: height,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              );
            },
          ),

          // Floating question marks
          AnimatedBuilder(
            animation: _checkmarkController,
            builder: (context, child) {
              return Stack(
                children: [
                  _buildFloatingParticle('?', -60, -40, 0.0),
                  _buildFloatingParticle('?', 50, 20, 0.33),
                  _buildFloatingParticle('?', 40, 60, 0.66),
                ],
              );
            },
          ),

          // Checkmarks
          AnimatedBuilder(
            animation: _checkmarkController,
            builder: (context, child) {
              return Stack(
                children: [
                  _buildCheckmark(-50, -20, 0.0),
                  _buildCheckmark(45, -30, 0.5),
                  _buildCheckmark(0, 70, 1.0),
                ],
              );
            },
          ),

          // Main clipboard icon
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              double floatOffset = 10 * _pulseController.value;
              double rotation = 0.05 * _pulseController.value;
              return Transform.translate(
                offset: Offset(0, floatOffset - 5),
                child: Transform.rotate(
                  angle: rotation - 0.025,
                  child: const Text(
                    '📋',
                    style: TextStyle(fontSize: 100),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingParticle(String emoji, double x, double y, double delay) {
    double animValue = (_checkmarkController.value - delay) % 1.0;
    double yOffset = -20 * animValue;
    double opacity = animValue < 0.25 ? 0.2 + (animValue / 0.25) * 0.4 :
    animValue > 0.75 ? 0.6 - ((animValue - 0.75) / 0.25) * 0.4 : 0.6;

    return Transform.translate(
      offset: Offset(x, y + yOffset),
      child: Opacity(
        opacity: opacity,
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  Widget _buildCheckmark(double x, double y, double delay) {
    double animValue = (_checkmarkController.value - delay) % 1.0;
    double scale = animValue < 0.1 ? animValue / 0.1 :
    animValue > 0.7 && animValue < 0.8 ? 1.0 : 0.0;

    return Transform.translate(
      offset: Offset(x, y),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.1),
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 2,
            ),
          ),
          child: const Center(
            child: Text(
              '✓',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}