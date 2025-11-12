import 'package:equatable/equatable.dart';

abstract class SuccessState extends Equatable {
  const SuccessState();

  @override
  List<Object> get props => [];
}

class SuccessInitial extends SuccessState {
  const SuccessInitial();
}

class SuccessAnimating extends SuccessState {
  const SuccessAnimating();
}

class SuccessCompleted extends SuccessState {
  const SuccessCompleted();
}

class SuccessNavigateToHome extends SuccessState {
  const SuccessNavigateToHome();
}