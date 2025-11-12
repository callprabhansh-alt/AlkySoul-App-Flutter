import 'package:flutter/material.dart';
import 'dart:math';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/strings.dart';

class OnboardingPage3 extends StatefulWidget {
  const OnboardingPage3({super.key});

  @override
  State<OnboardingPage3> createState() => _OnboardingPage3State();
}

class _OnboardingPage3State extends State<OnboardingPage3>
    with TickerProviderStateMixin {
  late AnimationController _illustrationController;
  late AnimationController _textController;
  late AnimationController _pulseController;
  late AnimationController _pulseRingController;
  late AnimationController _iconOrbitController;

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

    _pulseRingController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    _iconOrbitController = AnimationController(
      duration: const Duration(milliseconds: 6000),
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
    _pulseRingController.dispose();
    _iconOrbitController.dispose();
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
                    child: _buildConsultationIllustration(),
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
                AppStrings.onboarding3Title,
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
                AppStrings.onboarding3Description,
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

  Widget _buildConsultationIllustration() {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse rings
          AnimatedBuilder(
            animation: _pulseRingController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(3, (index) {
                  double delay = index * 0.33;
                  double animValue = (_pulseRingController.value - delay) % 1.0;

                  return Opacity(
                    opacity: 1.0 - animValue,
                    child: Container(
                      width: 120 + (130 * animValue),
                      height: 120 + (130 * animValue),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 3,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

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
                    gradient: AppColors.consultationGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryGreen.withOpacity(0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Orbiting health icons
          AnimatedBuilder(
            animation: _iconOrbitController,
            builder: (context, child) {
              return Stack(
                children: [
                  _buildOrbitingIcon('💊', 0.0, 70),
                  _buildOrbitingIcon('🩺', 0.33, 70),
                  _buildOrbitingIcon('💚', 0.66, 70),
                ],
              );
            },
          ),

          // Video call frame
          Positioned(
            top: 30,
            right: 30,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                double bounceOffset = 5 * _pulseController.value;
                return Transform.translate(
                  offset: Offset(0, bounceOffset - 2.5),
                  child: Container(
                    width: 50,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withOpacity(0.6),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white.withOpacity(0.1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildVideoDot(0.0),
                        const SizedBox(width: 5),
                        _buildVideoDot(0.75),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Main expert icon (SVG-like doctor)
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              double floatOffset = 12 * _pulseController.value;
              return Transform.translate(
                offset: Offset(0, floatOffset - 6),
                child: _buildDoctorIcon(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrbitingIcon(String emoji, double delay, double radius) {
    double angle = ((_iconOrbitController.value + delay) % 1.0) * 2 * pi;
    double x = radius * cos(angle);
    double y = radius * sin(angle);

    return Transform.translate(
      offset: Offset(x, y),
      child: Text(
        emoji,
        style: const TextStyle(fontSize: 28),
      ),
    );
  }

  Widget _buildVideoDot(double delay) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        double animValue = ((_pulseController.value + delay) % 1.0);
        double opacity = 0.3 + (0.7 * (1 - (animValue - 0.5).abs() * 2));
        double scale = 0.8 + (0.4 * (1 - (animValue - 0.5).abs() * 2));

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(opacity),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildDoctorIcon() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Person silhouette
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 50,
                height: 35,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                ),
              ),
            ],
          ),

          // Medical cross badge
          Positioned(
            top: 20,
            right: 15,
            child: Container(
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                color: AppColors.primaryLightGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withOpacity(0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  '+',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          // Stethoscope
          Positioned(
            bottom: 30,
            left: 20,
            child: CustomPaint(
              size: const Size(25, 25),
              painter: StethoscopePainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class StethoscopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Draw stethoscope curve
    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.2);
    path.quadraticBezierTo(
      0,
      size.height * 0.5,
      0,
      size.height * 0.8,
    );

    canvas.drawPath(path, paint);

    // Draw circle at bottom
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(0, size.height * 0.9),
      4,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}