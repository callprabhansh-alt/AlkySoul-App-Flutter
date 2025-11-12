import 'package:equatable/equatable.dart';

abstract class OtpState extends Equatable {
  const OtpState();

  @override
  List<Object> get props => [];
}

class OtpInitial extends OtpState {
  final String phoneNumber;
  final String countryCode;
  final int remainingTime;

  const OtpInitial({
    required this.phoneNumber,
    required this.countryCode,
    this.remainingTime = 30,
  });

  @override
  List<Object> get props => [phoneNumber, countryCode, remainingTime];
}

class OtpInProgress extends OtpState {
  final String otp;
  final int remainingTime;

  const OtpInProgress({
    required this.otp,
    required this.remainingTime,
  });

  @override
  List<Object> get props => [otp, remainingTime];
}

class OtpValid extends OtpState {
  final String otp;
  final int remainingTime;

  const OtpValid({
    required this.otp,
    required this.remainingTime,
  });

  @override
  List<Object> get props => [otp, remainingTime];
}

class OtpInvalid extends OtpState {
  final String errorMessage;

  const OtpInvalid(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}

class OtpVerifying extends OtpState {
  const OtpVerifying();
}

class OtpVerified extends OtpState {
  final String token;
  final int userId;
  final bool profileCompleted;
  final String message;

  const OtpVerified({
    required this.token,
    required this.userId,
    required this.profileCompleted,
    required this.message,
  });

  @override
  List<Object> get props => [token, userId, profileCompleted, message];
}

class OtpVerificationFailed extends OtpState {
  final String error;

  const OtpVerificationFailed(this.error);

  @override
  List<Object> get props => [error];
}

class OtpResending extends OtpState {
  const OtpResending();
}

class OtpResent extends OtpState {
  final int remainingTime;
  final String message;

  const OtpResent({
    this.remainingTime = 30,
    required this.message,
  });

  @override
  List<Object> get props => [remainingTime, message];
}

class OtpTimerExpired extends OtpState {
  const OtpTimerExpired();
}

class OtpNavigateToProfile extends OtpState {
  final String token;
  final int userId;

  const OtpNavigateToProfile({
    required this.token,
    required this.userId,
  });

  @override
  List<Object> get props => [token, userId];
}

class OtpNavigateToDashboard extends OtpState {
  final String token;
  final int userId;

  const OtpNavigateToDashboard({
    required this.token,
    required this.userId,
  });

  @override
  List<Object> get props => [token, userId];
}