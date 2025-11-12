import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import '../bloc/success_bloc.dart';
import '../bloc/success_event.dart';
import '../bloc/success_state.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';
import '../../../screen/Auth/WhoAccount.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkmarkController;
  late AnimationController _circleController;
  late AnimationController _textController;
  late AnimationController _confettiController;
  late AnimationController _buttonController;

  late Animation<double> _checkmarkAnimation;
  late Animation<double> _circleAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _buttonAnimation;

  final List<Confetti> _confettiList = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _generateConfetti();
    _startAnimations();
    context.read<SuccessBloc>().add(const SuccessStarted());
  }

  void _initializeAnimations() {
    // Checkmark animation
    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _checkmarkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _checkmarkController,
        curve: Curves.elasticOut,
      ),
    );

    // Circle animation
    _circleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _circleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _circleController,
        curve: Curves.easeOut,
      ),
    );

    // Text animation
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeIn,
      ),
    );

    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeOut,
      ),
    );

    // Confetti animation
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    // Button animation
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _buttonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _buttonController,
        curve: Curves.easeOut,
      ),
    );
  }

  void _generateConfetti() {
    final random = math.Random();
    for (int i = 0; i < 50; i++) {
      _confettiList.add(
        Confetti(
          color: [
            AppColors.primaryPurple,
            AppColors.primaryViolet,
            AppColors.primaryBlue,
            AppColors.primaryCyan,
            AppColors.primaryGreen,
            AppColors.primaryLightGreen,
            Colors.yellow,
            Colors.pink,
            Colors.orange,
          ][random.nextInt(9)],
          startX: random.nextDouble(),
          endY: 1.0 + random.nextDouble() * 0.3,
          duration: 2.0 + random.nextDouble(),
          delay: random.nextDouble() * 0.5,
          rotation: random.nextDouble() * 4 * math.pi,
        ),
      );
    }
  }

  void _startAnimations() async {
    // Start circle animation
    await _circleController.forward();

    // Start checkmark animation
    await _checkmarkController.forward();

    // Start confetti
    _confettiController.forward();

    // Start text animation
    await Future.delayed(const Duration(milliseconds: 200));
    _textController.forward();

    // Start button animation
    await Future.delayed(const Duration(milliseconds: 500));
    _buttonController.forward();
  }

  @override
  void dispose() {
    _checkmarkController.dispose();
    _circleController.dispose();
    _textController.dispose();
    _confettiController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SuccessBloc, SuccessState>(
      listener: (context, state) async {
        if (state is SuccessNavigateToHome) {
          // Get user_id from SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          final userId = prefs.getString('USER_ID') ?? '';

          // Navigate to UserInformationScreen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => UserInformationScreen(userId: userId),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundWhite,
        body: Stack(
          children: [
            // Confetti layer
            AnimatedBuilder(
              animation: _confettiController,
              builder: (context, child) {
                return CustomPaint(
                  painter: ConfettiPainter(
                    confettiList: _confettiList,
                    progress: _confettiController.value,
                  ),
                  size: Size.infinite,
                );
              },
            ),

            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Success checkmark
                      _buildSuccessCheckmark(),

                      const SizedBox(height: 50),

                      // Success title
                      FadeTransition(
                        opacity: _textFadeAnimation,
                        child: SlideTransition(
                          position: _textSlideAnimation,
                          child: const Text(
                            AppStrings.loginSuccessful,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Success message
                      FadeTransition(
                        opacity: _textFadeAnimation,
                        child: SlideTransition(
                          position: _textSlideAnimation,
                          child: Text(
                            AppStrings.welcomeBackMessage,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                              height: 1.6,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),

                      const SizedBox(height: 60),

                      // Get Started button
                      FadeTransition(
                        opacity: _buttonAnimation,
                        child: ScaleTransition(
                          scale: _buttonAnimation,
                          child: ElevatedButton(
                            onPressed: () {
                              context.read<SuccessBloc>().add(
                                const SuccessNavigateToDashboard(),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryPurple,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: const Text(
                              'Get Started',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Celebrate emoji
                      FadeTransition(
                        opacity: _textFadeAnimation,
                        child: const Text(
                          '🎉',
                          style: TextStyle(fontSize: 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCheckmark() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _circleAnimation,
        _checkmarkAnimation,
      ]),
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer ripple circles
            if (_circleAnimation.value > 0.3) ...[
              Opacity(
                opacity: 1.0 - _circleAnimation.value,
                child: Container(
                  width: 200 + (100 * _circleAnimation.value),
                  height: 200 + (100 * _circleAnimation.value),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryGreen.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],

            // Main circle
            Transform.scale(
              scale: _circleAnimation.value,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  gradient: AppColors.consultationGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.4),
                      blurRadius: 40,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),
            ),

            // Checkmark
            Transform.scale(
              scale: _checkmarkAnimation.value,
              child: Transform.rotate(
                angle: (1 - _checkmarkAnimation.value) * 0.5,
                child: const Icon(
                  Icons.check_rounded,
                  size: 100,
                  color: Colors.white,
                ),
              ),
            ),

            // Sparkle effects
            if (_checkmarkAnimation.value > 0.7) ...[
              _buildSparkle(0, -80, 0.0),
              _buildSparkle(60, -60, 0.2),
              _buildSparkle(80, 0, 0.4),
              _buildSparkle(60, 60, 0.6),
              _buildSparkle(0, 80, 0.8),
              _buildSparkle(-60, 60, 1.0),
              _buildSparkle(-80, 0, 1.2),
              _buildSparkle(-60, -60, 1.4),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSparkle(double x, double y, double delay) {
    final sparkleProgress = (_checkmarkAnimation.value - 0.7) / 0.3;
    final sparkleValue = (sparkleProgress - delay).clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(x, y),
      child: Opacity(
        opacity: sparkleValue > 0.5 ? 1.0 - ((sparkleValue - 0.5) * 2) : sparkleValue * 2,
        child: Transform.scale(
          scale: sparkleValue,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.yellow,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

// Confetti data class
class Confetti {
  final Color color;
  final double startX;
  final double endY;
  final double duration;
  final double delay;
  final double rotation;

  Confetti({
    required this.color,
    required this.startX,
    required this.endY,
    required this.duration,
    required this.delay,
    required this.rotation,
  });
}

// Confetti painter
class ConfettiPainter extends CustomPainter {
  final List<Confetti> confettiList;
  final double progress;

  ConfettiPainter({
    required this.confettiList,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var confetti in confettiList) {
      final adjustedProgress = ((progress - confetti.delay) / (confetti.duration / 3.0))
          .clamp(0.0, 1.0);

      if (adjustedProgress <= 0) continue;

      final x = size.width * confetti.startX;
      final y = size.height * confetti.endY * adjustedProgress;

      final paint = Paint()
        ..color = confetti.color.withOpacity(1.0 - adjustedProgress)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(confetti.rotation * adjustedProgress);

      // Draw confetti shapes
      final random = math.Random(confetti.hashCode);
      final shape = random.nextInt(3);

      if (shape == 0) {
        // Rectangle
        canvas.drawRect(
          const Rect.fromLTWH(-4, -8, 8, 16),
          paint,
        );
      } else if (shape == 1) {
        // Circle
        canvas.drawCircle(Offset.zero, 6, paint);
      } else {
        // Triangle
        final path = Path()
          ..moveTo(0, -8)
          ..lineTo(6, 8)
          ..lineTo(-6, 8)
          ..close();
        canvas.drawPath(path, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}