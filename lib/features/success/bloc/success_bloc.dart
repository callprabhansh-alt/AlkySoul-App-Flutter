import 'package:flutter_bloc/flutter_bloc.dart';
import 'success_event.dart';
import 'success_state.dart';

class SuccessBloc extends Bloc<SuccessEvent, SuccessState> {
  SuccessBloc() : super(const SuccessInitial()) {
    on<SuccessStarted>(_onSuccessStarted);
    on<SuccessAnimationCompleted>(_onAnimationCompleted);
    on<SuccessNavigateToDashboard>(_onNavigateToDashboard);
  }

  Future<void> _onSuccessStarted(
      SuccessStarted event,
      Emitter<SuccessState> emit,
      ) async {
    emit(const SuccessAnimating());

    // Wait for animation to complete
    await Future.delayed(const Duration(seconds: 3));

    emit(const SuccessCompleted());
  }

  void _onAnimationCompleted(
      SuccessAnimationCompleted event,
      Emitter<SuccessState> emit,
      ) {
    emit(const SuccessCompleted());
  }

  void _onNavigateToDashboard(
      SuccessNavigateToDashboard event,
      Emitter<SuccessState> emit,
      ) {
    emit(const SuccessNavigateToHome());
  }
}