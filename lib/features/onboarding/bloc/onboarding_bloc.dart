import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final SharedPreferences sharedPreferences;

  OnboardingBloc({required this.sharedPreferences})
      : super(const OnboardingInitial()) {
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingSkipped>(_onSkipped);
    on<OnboardingCompleted>(_onCompleted);
  }

  void _onPageChanged(
      OnboardingPageChanged event,
      Emitter<OnboardingState> emit,
      ) {
    emit(OnboardingInProgress(event.pageIndex));
  }

  Future<void> _onSkipped(
      OnboardingSkipped event,
      Emitter<OnboardingState> emit,
      ) async {
    await _setOnboardingComplete();
    emit(const OnboardingNavigateToLogin());
  }

  Future<void> _onCompleted(
      OnboardingCompleted event,
      Emitter<OnboardingState> emit,
      ) async {
    await _setOnboardingComplete();
    emit(const OnboardingNavigateToLogin());
  }

  Future<void> _setOnboardingComplete() async {
    await sharedPreferences.setBool('onboarding_complete', true);
  }
}