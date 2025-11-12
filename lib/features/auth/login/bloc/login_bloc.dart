import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_event.dart';
import 'login_state.dart';
import '../../../../core/services/api_service.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final ApiService apiService;

  LoginBloc({required this.apiService}) : super(const LoginInitial()) {
    on<LoginPhoneNumberChanged>(_onPhoneNumberChanged);
    on<LoginCountryCodeChanged>(_onCountryCodeChanged);
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  String _countryCode = '+91';
  String _phoneNumber = '';

  void _onPhoneNumberChanged(
      LoginPhoneNumberChanged event,
      Emitter<LoginState> emit,
      ) {
    _phoneNumber = event.phoneNumber;

    if (_phoneNumber.isEmpty) {
      emit(LoginInitial(countryCode: _countryCode, phoneNumber: _phoneNumber));
    } else if (_isValidPhoneNumber(_phoneNumber)) {
      emit(LoginValid(phoneNumber: _phoneNumber, countryCode: _countryCode));
    } else {
      emit(LoginInitial(countryCode: _countryCode, phoneNumber: _phoneNumber));
    }
  }

  void _onCountryCodeChanged(
      LoginCountryCodeChanged event,
      Emitter<LoginState> emit,
      ) {
    _countryCode = event.countryCode;
    emit(LoginInitial(countryCode: _countryCode, phoneNumber: _phoneNumber));
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event,
      Emitter<LoginState> emit,
      ) async {
    if (!_isValidPhoneNumber(event.phoneNumber)) {
      emit(const LoginInvalid('Please enter a valid 10-digit mobile number'));
      return;
    }

    emit(const LoginLoading());

    try {
      // Clean phone number (remove spaces and special characters)
      final cleanNumber = event.phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      print('📞 Sending OTP to: $cleanNumber');

      // Call API to send OTP
      final response = await apiService.sendOTP(cleanNumber);

      if (response['success'] == true) {
        print('✅ OTP sent successfully');

        emit(LoginSuccess(
          phoneNumber: event.phoneNumber,
          countryCode: _countryCode,
          message: response['message'] ?? 'OTP sent successfully',
        ));

        // Wait a bit before navigation
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate to OTP screen
        emit(LoginNavigateToOTP(
          phoneNumber: event.phoneNumber,
          countryCode: _countryCode,
          message: response['message'] ?? 'OTP sent successfully',
        ));
      } else {
        print('❌ Failed to send OTP: ${response['message']}');
        emit(LoginFailure(response['message'] ?? 'Failed to send OTP'));
      }
    } catch (e) {
      print('❌ Exception in login: $e');
      emit(LoginFailure('Network error. Please check your connection.'));
    }
  }

  bool _isValidPhoneNumber(String phoneNumber) {
    // Remove any spaces or special characters
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    // Check if it's exactly 10 digits
    return cleanNumber.length == 10;
  }
}