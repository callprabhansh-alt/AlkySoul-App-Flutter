import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';
import '../../../main.dart';
import '../../auth/profile/bloc/profile_bloc.dart';
import '../../auth/profile/presentation/profile_screen.dart';
import '../../onboarding/bloc/onboarding_bloc.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../../screen/DashboardScreen.dart';
import '../bloc/splash_bloc.dart';
import '../bloc/splash_event.dart';
import '../bloc/splash_state.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _shimmerController;
  late AnimationController _pulseController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoRotationAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkUserSession();
  }

  void _initializeAnimations() {
    // Logo entrance animation
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _logoRotationAnimation = Tween<double>(begin: -180, end: 0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    // Text fade animation
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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

    // Shimmer effect
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _shimmerController,
        curve: Curves.linear,
      ),
    );

    // Pulse animation
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Start animations
    _logoController.forward().then((_) {
      _textController.forward();
    });
  }

  Future<void> _checkUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Wait for minimum splash duration (2 seconds)
      await Future.delayed(const Duration(seconds: 2));

      // Check if user is logged in
      final isLoggedIn = prefs.getBool('IS_LOGGED_IN') ?? false;

      // Get user_id as int and auth_token with lowercase keys
      final userId = prefs.getInt('user_id') ?? 0;  // Changed to getInt and lowercase
      final authToken = prefs.getString('auth_token') ?? '';  // Changed to lowercase
      final profileCompleted = prefs.getBool('profile_completed') ?? false;

      print('🔍 Session Check:');
      print('   Is Logged In: $isLoggedIn');
      print('   User ID: $userId');
      print('   Auth Token: ${authToken.isNotEmpty ? 'Present' : 'Empty'}');
      print('   Profile Completed: $profileCompleted');

      if (!mounted) return;

      // Wrap navigation in addPostFrameCallback to avoid layout issues
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        // Check if user is logged in with valid credentials
        if (isLoggedIn && userId > 0 && authToken.isNotEmpty) {
          // Check profile completion status from SharedPreferences
          if (profileCompleted) {
            // Profile is complete - navigate to Dashboard
            print('➡️ Navigating to Dashboard');
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DashboardScreen(),
              ),
            );
          } else {
            // Profile is incomplete - navigate to Profile Screen
            print('➡️ Navigating to Profile Setup');
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => ProfileBloc(
                    sharedPreferences: prefs,
                    apiService: ApiService(),
                  ),
                  child: const ProfileScreen(),
                ),
              ),
            );
          }
        } else {
          // User is not logged in, navigate to Onboarding
          print('➡️ Navigating to Onboarding');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (context) => OnboardingBloc(
                  sharedPreferences: sharedPreferences,
                ),
                child: const OnboardingScreen(),
              ),
            ),
          );
        }
      });
    } catch (e) {
      print('❌ Error checking user session: $e');
      // On error, navigate to Onboarding
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (context) => OnboardingBloc(
                  sharedPreferences: sharedPreferences,
                ),
                child: const OnboardingScreen(),
              ),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _shimmerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.splashGradient,
            ),
          ),

          // Shimmer Effect
          AnimatedBuilder(
            animation: _shimmerAnimation,
            builder: (context, child) {
              return Positioned(
                top: -MediaQuery.of(context).size.height * 0.5,
                left: MediaQuery.of(context).size.width * _shimmerAnimation.value -
                    MediaQuery.of(context).size.width * 0.5,
                child: Transform.rotate(
                  angle: 0.785398, // 45 degrees
                  child: Container(
                    width: MediaQuery.of(context).size.width * 2,
                    height: MediaQuery.of(context).size.height * 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo with animations
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _logoScaleAnimation,
                    _logoRotationAnimation,
                    _pulseAnimation,
                  ]),
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _logoScaleAnimation.value * _pulseAnimation.value,
                      child: Transform.rotate(
                        angle: _logoRotationAnimation.value * 3.14159 / 180,
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 40,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'asset/applogoo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: const BoxDecoration(
                                    gradient: AppColors.waterGradient,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'A',
                                      style: GoogleFonts.poppins(
                                        fontSize: 80,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                // App Name with fade animation
                FadeTransition(
                  opacity: _textFadeAnimation,
                  child: SlideTransition(
                    position: _textSlideAnimation,
                    child: Text(
                      AppStrings.appName,
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Tagline with fade animation
                FadeTransition(
                  opacity: _textFadeAnimation,
                  child: SlideTransition(
                    position: _textSlideAnimation,
                    child: Text(
                      AppStrings.appTagline,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w300,
                        color: Colors.white.withOpacity(0.9),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                // Loading Dots
                FadeTransition(
                  opacity: _textFadeAnimation,
                  child: const LoadingDots(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            double delay = index * 0.16;
            double animValue = (_controller.value - delay) % 1.0;
            double scale = animValue < 0.4 ? animValue / 0.4 : 1.0;
            double opacity = animValue < 0.4
                ? 0.5 + (animValue / 0.4) * 0.5
                : 1.0;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity([0.9, 0.95, 1.0][index]),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}