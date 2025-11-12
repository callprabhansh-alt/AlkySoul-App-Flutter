import 'package:flutter_bloc/flutter_bloc.dart';
import 'splash_event.dart';
import 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(const SplashInitial()) {
    on<SplashStarted>(_onSplashStarted);
    on<SplashCompleted>(_onSplashCompleted);
  }

  Future<void> _onSplashStarted(
      SplashStarted event,
      Emitter<SplashState> emit,
      ) async {
    emit(const SplashLoading());

    // Simulate loading time (3 seconds as per design)
    await Future.delayed(const Duration(seconds: 3));

    emit(const SplashLoaded());
  }

  Future<void> _onSplashCompleted(
      SplashCompleted event,
      Emitter<SplashState> emit,
      ) async {
    // Check if user has completed onboarding
    // For now, always navigate to onboarding
    // In production, check SharedPreferences
    emit(const SplashNavigateToOnboarding());
  }
}