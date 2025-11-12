import 'package:equatable/equatable.dart';

abstract class SuccessEvent extends Equatable {
  const SuccessEvent();

  @override
  List<Object> get props => [];
}

class SuccessStarted extends SuccessEvent {
  const SuccessStarted();
}

class SuccessAnimationCompleted extends SuccessEvent {
  const SuccessAnimationCompleted();
}

class SuccessNavigateToDashboard extends SuccessEvent {
  const SuccessNavigateToDashboard();
}