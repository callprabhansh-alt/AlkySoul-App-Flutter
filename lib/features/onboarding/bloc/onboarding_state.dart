import 'package:equatable/equatable.dart';

abstract class OnboardingState extends Equatable {
  const OnboardingState();

  @override
  List<Object> get props => [];
}

class OnboardingInitial extends OnboardingState {
  final int currentPage;

  const OnboardingInitial({this.currentPage = 0});

  @override
  List<Object> get props => [currentPage];
}

class OnboardingInProgress extends OnboardingState {
  final int currentPage;

  const OnboardingInProgress(this.currentPage);

  @override
  List<Object> get props => [currentPage];
}

class OnboardingFinished extends OnboardingState {
  const OnboardingFinished();
}

class OnboardingNavigateToLogin extends OnboardingState {
  const OnboardingNavigateToLogin();
}