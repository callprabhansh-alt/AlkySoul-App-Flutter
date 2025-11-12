import 'package:equatable/equatable.dart';

abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

class LoginInitial extends LoginState {
  final String countryCode;
  final String phoneNumber;

  const LoginInitial({
    this.countryCode = '+91',
    this.phoneNumber = '',
  });

  @override
  List<Object> get props => [countryCode, phoneNumber];
}

class LoginValidating extends LoginState {
  const LoginValidating();
}

class LoginValid extends LoginState {
  final String phoneNumber;
  final String countryCode;

  const LoginValid({
    required this.phoneNumber,
    required this.countryCode,
  });

  @override
  List<Object> get props => [phoneNumber, countryCode];
}

class LoginInvalid extends LoginState {
  final String errorMessage;

  const LoginInvalid(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}

class LoginLoading extends LoginState {
  const LoginLoading();
}

class LoginSuccess extends LoginState {
  final String phoneNumber;
  final String countryCode;
  final String message;

  const LoginSuccess({
    required this.phoneNumber,
    required this.countryCode,
    required this.message,
  });

  @override
  List<Object> get props => [phoneNumber, countryCode, message];
}

class LoginFailure extends LoginState {
  final String error;

  const LoginFailure(this.error);

  @override
  List<Object> get props => [error];
}

class LoginNavigateToOTP extends LoginState {
  final String phoneNumber;
  final String countryCode;
  final String message;

  const LoginNavigateToOTP({
    required this.phoneNumber,
    required this.countryCode,
    required this.message,
  });

  @override
  List<Object> get props => [phoneNumber, countryCode, message];
}