import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object> get props => [];
}

class LoginPhoneNumberChanged extends LoginEvent {
  final String phoneNumber;

  const LoginPhoneNumberChanged(this.phoneNumber);

  @override
  List<Object> get props => [phoneNumber];
}

class LoginSubmitted extends LoginEvent {
  final String phoneNumber;

  const LoginSubmitted(this.phoneNumber);

  @override
  List<Object> get props => [phoneNumber];
}

class LoginCountryCodeChanged extends LoginEvent {
  final String countryCode;

  const LoginCountryCodeChanged(this.countryCode);

  @override
  List<Object> get props => [countryCode];
}