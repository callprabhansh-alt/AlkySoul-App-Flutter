import 'package:equatable/equatable.dart';

abstract class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object> get props => [];
}

class OtpChanged extends OtpEvent {
  final String otp;
  final int index;

  const OtpChanged({required this.otp, required this.index});

  @override
  List<Object> get props => [otp, index];
}

class OtpSubmitted extends OtpEvent {
  final String otp;

  const OtpSubmitted(this.otp);

  @override
  List<Object> get props => [otp];
}

class OtpResendRequested extends OtpEvent {
  const OtpResendRequested();
}

class OtpTimerTicked extends OtpEvent {
  final int duration;

  const OtpTimerTicked(this.duration);

  @override
  List<Object> get props => [duration];
}

class OtpTimerStarted extends OtpEvent {
  const OtpTimerStarted();
}