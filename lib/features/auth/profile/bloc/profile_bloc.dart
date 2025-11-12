import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_event.dart';
import 'profile_state.dart';
import '../../../../core/services/api_service.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final SharedPreferences sharedPreferences;
  final ApiService apiService;

  String _name = '';
  String _email = '';
  String _age = '';
  String _gender = '';
  String _password = '';

  ProfileBloc({
    required this.sharedPreferences,
    required this.apiService,
  }) : super(const ProfileInitial()) {
    on<ProfileNameChanged>(_onNameChanged);
    on<ProfileEmailChanged>(_onEmailChanged);
    on<ProfileAgeChanged>(_onAgeChanged);
    on<ProfileGenderChanged>(_onGenderChanged);
    on<ProfileSubmitted>(_onProfileSubmitted);
  }

  void _onNameChanged(
      ProfileNameChanged event,
      Emitter<ProfileState> emit,
      ) {
    _name = event.name;
    _validateAndEmit(emit);
  }

  void _onEmailChanged(
      ProfileEmailChanged event,
      Emitter<ProfileState> emit,
      ) {
    _email = event.email;
    _validateAndEmit(emit);
  }

  void _onAgeChanged(
      ProfileAgeChanged event,
      Emitter<ProfileState> emit,
      ) {
    _age = event.age;
    _validateAndEmit(emit);
  }

  void _onGenderChanged(
      ProfileGenderChanged event,
      Emitter<ProfileState> emit,
      ) {
    _gender = event.gender;
    _validateAndEmit(emit);
  }

  void _validateAndEmit(Emitter<ProfileState> emit) {
    if (_name.isEmpty || _email.isEmpty || _age.isEmpty || _gender.isEmpty) {
      emit(ProfileInitial(
        name: _name,
        email: _email,
        age: _age,
        gender: _gender,
      ));
      return;
    }

    // Validate email
    if (!_isValidEmail(_email)) {
      emit(ProfileInvalid(
        errorMessage: 'Please enter a valid email address',
        name: _name,
        email: _email,
        age: _age,
        gender: _gender,
      ));
      return;
    }

    // Validate age
    final ageInt = int.tryParse(_age);
    if (ageInt == null || ageInt < 1 || ageInt > 120) {
      emit(ProfileInvalid(
        errorMessage: 'Please enter a valid age (1-120)',
        name: _name,
        email: _email,
        age: _age,
        gender: _gender,
      ));
      return;
    }

    // All valid
    emit(ProfileValid(
      name: _name,
      email: _email,
      age: _age,
      gender: _gender,
    ));
  }

  Future<void> _onProfileSubmitted(
      ProfileSubmitted event,
      Emitter<ProfileState> emit,
      ) async {

    print('🔄 ========== PROFILE SUBMISSION STARTED ==========');
    print('📝 Form Data:');
    print('   Name: ${event.name}');
    print('   Email: ${event.email}');
    print('   Age: ${event.age}');
    print('   Gender: ${event.gender}');
    print('   Password Length: ${event.password.length}');

    // Validate all fields
    if (event.name.trim().isEmpty) {
      print('❌ Validation Failed: Name is empty');
      emit(const ProfileSaveFailed('Please enter your name'));
      return;
    }

    if (!_isValidEmail(event.email)) {
      print('❌ Validation Failed: Invalid email format');
      emit(ProfileSaveFailed('Please enter a valid email address'));
      return;
    }

    final ageInt = int.tryParse(event.age);
    if (ageInt == null || ageInt < 1 || ageInt > 120) {
      print('❌ Validation Failed: Invalid age - ${event.age}');
      emit(ProfileSaveFailed('Please enter a valid age (1-120)'));
      return;
    }

    if (event.gender.trim().isEmpty) {
      print('❌ Validation Failed: Gender not selected');
      emit(ProfileSaveFailed('Please select your gender'));
      return;
    }

    if (event.password.length < 6) {
      print('❌ Validation Failed: Password too short (${event.password.length} chars)');
      emit(ProfileSaveFailed('Password must be at least 6 characters'));
      return;
    }

    print('✅ All validations passed');
    emit(const ProfileSaving());

    try {
      // Get token and user_id from SharedPreferences
      final token = sharedPreferences.getString('auth_token') ?? '';
      final userId = sharedPreferences.getInt('user_id') ?? 0;

      print('🔐 Auth Data from SharedPreferences:');
      print('   Token: ${token.isEmpty ? "EMPTY" : "${token.substring(0, 20)}..."}');
      print('   User ID: $userId');

      if (token.isEmpty) {
        print('❌ ERROR: Auth token is empty!');
        emit(const ProfileSaveFailed('Authentication error. Please login again.'));
        return;
      }

      if (userId == 0) {
        print('❌ ERROR: User ID is 0!');
        emit(const ProfileSaveFailed('Authentication error. Please login again.'));
        return;
      }

      print('📤 Preparing API Request:');
      print('   Endpoint: update_profile.php');
      print('   User ID: $userId');
      print('   Name: ${event.name}');
      print('   Age: $ageInt');
      print('   Gender: ${event.gender.toLowerCase()}');
      print('   Email: ${event.email}');

      // Call API to update profile
      final response = await apiService.updateProfile(
        token: token,
        userId: userId,
        name: event.name.trim(),
        age: ageInt,
        gender: event.gender.toLowerCase(),
        emailId: event.email.trim(),
        password: event.password,
      );

      print('📥 API Response:');
      print('   Success: ${response['success']}');
      print('   Message: ${response['message']}');
      print('   Full Response: $response');

      if (response['success'] == true) {
        print('✅ Profile update API call successful');

        final userData = response['user_data'];

        if (userData == null) {
          print('⚠️ WARNING: user_data is null in response');
          emit(ProfileSaveFailed('Invalid response from server'));
          return;
        }

        print('💾 Saving data to SharedPreferences:');
        print('   Name: ${userData['name']}');
        print('   Email: ${userData['email_id']}');
        print('   Age: ${userData['age']}');
        print('   Gender: ${userData['gender']}');

        // Save profile data to SharedPreferences
        await sharedPreferences.setString('user_name', userData['name'] ?? '');
        await sharedPreferences.setString('user_email', userData['email_id'] ?? '');
        await sharedPreferences.setInt('user_age', userData['age'] ?? 0);
        await sharedPreferences.setString('user_gender', userData['gender'] ?? '');
        await sharedPreferences.setBool('profile_completed', true);

        print('✅ Data saved to SharedPreferences successfully');

        emit(ProfileSaved(
          message: response['message'] ?? 'Profile completed successfully',
          userData: userData,
        ));

        // Navigate to success screen
        await Future.delayed(const Duration(milliseconds: 500));

        print('🔄 Navigating to Success Screen');
        emit(ProfileNavigateToSuccess(userData: userData));
        print('✅ ========== PROFILE SUBMISSION COMPLETED ==========');
      } else {
        print('❌ Profile update API returned success: false');
        print('   Error Message: ${response['message']}');
        emit(ProfileSaveFailed(
          response['message'] ?? 'Failed to update profile',
        ));
      }
    } catch (e, stackTrace) {
      print('❌ ========== EXCEPTION OCCURRED ==========');
      print('Exception: $e');
      print('Stack Trace: $stackTrace');
      emit(ProfileSaveFailed(
        'Network error. Please check your connection.',
      ));
    }
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }
}