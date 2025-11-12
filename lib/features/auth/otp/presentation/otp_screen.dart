import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../screen/Auth/WhoAccount.dart';
import '../../../../screen/DashboardScreen.dart';
import '../bloc/otp_bloc.dart';
import '../bloc/otp_event.dart';
import '../bloc/otp_state.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/services/api_service.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../profile/presentation/profile_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String countryCode;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with TickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(
    6,
        (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    6,
        (index) => FocusNode(),
  );

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _bounceController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();

    // Auto focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );

    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _bounceController,
        curve: Curves.elasticOut,
      ),
    );
  }

  void _startAnimations() {
    _fadeController.forward();
    _slideController.forward();
    _bounceController.forward();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _fadeController.dispose();
    _slideController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  String _getOtp() {
    return _controllers.map((c) => c.text).join();
  }

  void _clearOtp() {
    for (var controller in _controllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
  }

  // Save user session after successful login
  Future<void> _saveUserSession(String userId, String authToken) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('IS_LOGGED_IN', true);
      await prefs.setString('USER_ID', userId);
      await prefs.setString('AUTH_TOKEN', authToken);
      await prefs.setString('PHONE_NUMBER', widget.phoneNumber);
      await prefs.setString('COUNTRY_CODE', widget.countryCode);
      await prefs.setString('LOGIN_TIME', DateTime.now().toIso8601String());
      print('[SESSION] User session saved successfully');
    } catch (e) {
      print('[SESSION] Error saving user session: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OtpBloc, OtpState>(
      listener: (context, state) async {
        if (state is OtpVerified) {
          // Save user session with profile_completed status
          final prefs = await SharedPreferences.getInstance();

          // Get profile_completed from state or prefs
          final profileCompleted = prefs.getBool('profile_completed') ?? false;

          await _saveUserSession(
            prefs.getString('USER_ID') ?? '',
            prefs.getString('AUTH_TOKEN') ?? '',
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );

          // Navigate based on profile completion
          if (profileCompleted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DashboardScreen(),
              ),
            );
          } else {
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
        } else if (state is OtpNavigateToProfile) {
          final prefs = await SharedPreferences.getInstance();

          await _saveUserSession(
            prefs.getString('USER_ID') ?? '',
            prefs.getString('AUTH_TOKEN') ?? '',
          );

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
        } else if (state is OtpNavigateToDashboard) {
          final prefs = await SharedPreferences.getInstance();

          await _saveUserSession(
            prefs.getString('USER_ID') ?? '',
            prefs.getString('AUTH_TOKEN') ?? '',
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(),
            ),
          );
        } else if (state is OtpVerificationFailed) {
          _clearOtp();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.error,
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (state is OtpResent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundWhite,
        body: SafeArea(
          child: Stack(
            children: [
              // Main content - NO SCROLL
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),

                    // OTP illustration
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: _buildOtpIllustration(),
                    ),

                    const SizedBox(height: 24),

                    // Title
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Text(
                          AppStrings.verifyOTP,
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Subtitle
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                            children: [
                              const TextSpan(
                                text: AppStrings.enterCodeSentTo + '\n',
                              ),
                              TextSpan(
                                text: '${widget.countryCode} ${widget.phoneNumber}',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Edit number button
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: AppColors.primaryPurple,
                        ),
                        label: Text(
                          AppStrings.editNumber,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // OTP input boxes - 6 digits
                    ScaleTransition(
                      scale: _bounceAnimation,
                      child: _buildOtpFields(),
                    ),

                    const SizedBox(height: 20),

                    // Timer and resend
                    BlocBuilder<OtpBloc, OtpState>(
                      builder: (context, state) {
                        int remainingTime = 0;
                        bool isResending = false;

                        if (state is OtpInitial) {
                          remainingTime = state.remainingTime;
                        } else if (state is OtpInProgress) {
                          remainingTime = state.remainingTime;
                        } else if (state is OtpValid) {
                          remainingTime = state.remainingTime;
                        } else if (state is OtpResent) {
                          remainingTime = state.remainingTime;
                        } else if (state is OtpResending) {
                          isResending = true;
                        }

                        return FadeTransition(
                          opacity: _fadeAnimation,
                          child: Center(
                            child: remainingTime > 0
                                ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${AppStrings.resendOTPIn} ${_formatTime(remainingTime)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            )
                                : TextButton(
                              onPressed: isResending
                                  ? null
                                  : () {
                                _clearOtp();
                                context.read<OtpBloc>().add(
                                  const OtpResendRequested(),
                                );
                              },
                              child: isResending
                                  ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                                  : Text(
                                AppStrings.resendOTP,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // Info message
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.borderGrey.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.primaryPurple,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                AppStrings.didntReceiveCode,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Verify button
                    BlocBuilder<OtpBloc, OtpState>(
                      builder: (context, state) {
                        final isVerifying = state is OtpVerifying;
                        final isValid = state is OtpValid;

                        return FadeTransition(
                          opacity: _fadeAnimation,
                          child: ElevatedButton(
                            onPressed: isVerifying
                                ? null
                                : () {
                              final otp = _getOtp();
                              context.read<OtpBloc>().add(
                                OtpSubmitted(otp),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isValid
                                  ? AppColors.primaryPurple
                                  : AppColors.buttonDisabled,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: isValid ? 2 : 0,
                            ),
                            child: isVerifying
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                                : Text(
                              AppStrings.verifyAndContinue,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // Fixed back button
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOtpIllustration() {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        gradient: AppColors.splashGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.lock_outline_rounded,
          size: 70,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildOtpFields() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400), // Max width for larger screens
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate dynamic box size based on available width
          final availableWidth = constraints.maxWidth;
          final boxCount = 6;
          final totalSpacing = (boxCount - 1) * 8.0; // 8px spacing between boxes
          final boxWidth = (availableWidth - totalSpacing) / boxCount;
          final boxSize = boxWidth.clamp(40.0, 55.0); // Min 40, Max 55

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: index == 0 || index == 5 ? 0 : 4,
                ),
                child: _buildDynamicOtpBox(index, boxSize),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildDynamicOtpBox(int index, double size) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        style: GoogleFonts.poppins(
          fontSize: size * 0.4, // Dynamic font size based on box size
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: _controllers[index].text.isNotEmpty
              ? AppColors.primaryPurple.withOpacity(0.05)
              : Colors.white,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size * 0.18), // Dynamic border radius
            borderSide: BorderSide(
              color: _controllers[index].text.isNotEmpty
                  ? AppColors.primaryPurple
                  : AppColors.borderGrey,
              width: 1.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size * 0.18),
            borderSide: BorderSide(
              color: _controllers[index].text.isNotEmpty
                  ? AppColors.primaryPurple
                  : AppColors.borderGrey,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size * 0.18),
            borderSide: const BorderSide(
              color: AppColors.primaryPurple,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size * 0.18),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1.5,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size * 0.18),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 2,
            ),
          ),
        ),
        onChanged: (value) {
          // Auto-focus next field
          if (value.isNotEmpty) {
            if (index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else {
              _focusNodes[index].unfocus();
              // Auto-submit when all fields are filled
              final otp = _getOtp();
              if (otp.length == 6) {
                context.read<OtpBloc>().add(OtpSubmitted(otp));
              }
            }
          } else if (value.isEmpty && index > 0) {
            // Handle backspace - focus previous field
            _focusNodes[index - 1].requestFocus();
          }

          // Update state for visual feedback
          setState(() {});

          // Notify bloc
          context.read<OtpBloc>().add(
            OtpChanged(otp: _getOtp(), index: index),
          );
        },
        onTap: () {
          // Select all text on tap for easy replacement
          _controllers[index].selection = TextSelection(
            baseOffset: 0,
            extentOffset: _controllers[index].text.length,
          );
        },
      ),
    );
  }


  String _formatTime(int seconds) {
    return '${(seconds ~/ 60).toString().padLeft(1, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}