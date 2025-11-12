import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'otp_event.dart';
import 'otp_state.dart';
import '../../../../core/services/api_service.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  final String phoneNumber;
  final String countryCode;
  final ApiService apiService;
  final SharedPreferences sharedPreferences;

  Timer? _timer;
  int _remainingTime = 30;
  String _currentOtp = '';

  OtpBloc({
    required this.phoneNumber,
    required this.countryCode,
    required this.apiService,
    required this.sharedPreferences,
  }) : super(OtpInitial(
    phoneNumber: phoneNumber,
    countryCode: countryCode,
    remainingTime: 30,
  )) {
    on<OtpChanged>(_onOtpChanged);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<OtpResendRequested>(_onOtpResendRequested);
    on<OtpTimerTicked>(_onTimerTicked);
    on<OtpTimerStarted>(_onTimerStarted);

    // Start timer automatically
    add(const OtpTimerStarted());
  }

  void _onOtpChanged(
      OtpChanged event,
      Emitter<OtpState> emit,
      ) {
    _currentOtp = event.otp;

    if (_currentOtp.length == 6) {
      emit(OtpValid(otp: _currentOtp, remainingTime: _remainingTime));
    } else {
      emit(OtpInProgress(otp: _currentOtp, remainingTime: _remainingTime));
    }
  }

  Future<void> _onOtpSubmitted(
      OtpSubmitted event,
      Emitter<OtpState> emit,
      ) async {
    if (event.otp.length != 6) {
      emit(const OtpInvalid('Please enter all 6 digits'));
      return;
    }

    emit(const OtpVerifying());

    try {
      // Clean phone number (remove spaces and special characters)
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      print('🔐 Verifying OTP: ${event.otp} for mobile: $cleanNumber');

      // Call API to verify OTP
      final response = await apiService.verifyOTP(cleanNumber, event.otp);

      if (response['success'] == true) {
        print('✅ OTP verified successfully');

        // Extract data from response and convert userId to int
        final userIdRaw = response['user_id'];
        final userId = userIdRaw is int ? userIdRaw : int.tryParse(userIdRaw.toString()) ?? 0;
        final token = response['token'] ?? '';
        final profileCompleted = response['profile_completed'] ?? false;

        // Save with lowercase keys for profile screen
        await sharedPreferences.setInt('user_id', userId); // As int with lowercase
        await sharedPreferences.setString('auth_token', token); // Lowercase
        await sharedPreferences.setBool('profile_completed', profileCompleted);

        // Also save other session data
        await sharedPreferences.setBool('IS_LOGGED_IN', true);
        await sharedPreferences.setString('PHONE_NUMBER', cleanNumber);
        await sharedPreferences.setString('COUNTRY_CODE', countryCode);
        await sharedPreferences.setString('LOGIN_TIME', DateTime.now().toIso8601String());

        // Optional: Keep uppercase for backward compatibility
        await sharedPreferences.setString('USER_ID', userId.toString());
        await sharedPreferences.setString('AUTH_TOKEN', token);

        print('💾 Session saved - User ID: $userId, Token: $token, Profile Completed: $profileCompleted');

        // Cancel timer
        _timer?.cancel();

        // Emit verified state
        emit(OtpVerified(
          token: token,
          userId: userId,
          profileCompleted: profileCompleted,
          message: response['message'] ?? 'Login successful',
        ));

        // Wait a bit before navigation
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate based on profile completion status
        if (profileCompleted == true) {
          print('✅ Profile completed - Navigating to Dashboard');
          emit(OtpNavigateToDashboard(
            token: token,
            userId: userId,
          ));
        } else {
          print('📝 Profile incomplete - Navigating to Profile Setup');
          emit(OtpNavigateToProfile(
            token: token,
            userId: userId,
          ));
        }
      } else {
        print('❌ OTP verification failed: ${response['message']}');
        emit(OtpVerificationFailed(
          response['message'] ?? 'Invalid OTP. Please try again.',
        ));
      }
    } catch (e) {
      print('❌ Exception in OTP verification: $e');
      emit(OtpVerificationFailed(
        'Network error. Please check your connection.',
      ));
    }
  }
  Future<void> _onOtpResendRequested(
      OtpResendRequested event,
      Emitter<OtpState> emit,
      ) async {
    emit(const OtpResending());

    try {
      // Clean phone number
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      print('📲 Resending OTP to: $cleanNumber');

      // Call API to resend OTP
      final response = await apiService.sendOTP(cleanNumber);

      if (response['success'] == true) {
        print('✅ OTP resent successfully');

        _remainingTime = 30;
        emit(OtpResent(
          remainingTime: _remainingTime,
          message: response['message'] ?? 'OTP sent successfully',
        ));

        // Restart timer
        _timer?.cancel();
        add(const OtpTimerStarted());
      } else {
        print('❌ Failed to resend OTP: ${response['message']}');
        emit(OtpVerificationFailed(
          response['message'] ?? 'Failed to resend OTP',
        ));
      }
    } catch (e) {
      print('❌ Exception in resend OTP: $e');
      emit(OtpVerificationFailed(
        'Network error. Please check your connection.',
      ));
    }
  }

  void _onTimerStarted(
      OtpTimerStarted event,
      Emitter<OtpState> emit,
      ) {
    _timer?.cancel();
    _remainingTime = 30;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        add(OtpTimerTicked(_remainingTime - 1));
      } else {
        timer.cancel();
      }
    });
  }

  void _onTimerTicked(
      OtpTimerTicked event,
      Emitter<OtpState> emit,
      ) {
    _remainingTime = event.duration;

    if (_remainingTime == 0) {
      emit(const OtpTimerExpired());
    } else {
      if (_currentOtp.length == 6) {
        emit(OtpValid(otp: _currentOtp, remainingTime: _remainingTime));
      } else {
        emit(OtpInProgress(otp: _currentOtp, remainingTime: _remainingTime));
      }
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}