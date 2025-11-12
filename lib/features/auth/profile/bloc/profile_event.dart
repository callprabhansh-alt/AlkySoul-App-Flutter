import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class ProfileNameChanged extends ProfileEvent {
  final String name;

  const ProfileNameChanged(this.name);

  @override
  List<Object> get props => [name];
}

class ProfileEmailChanged extends ProfileEvent {
  final String email;

  const ProfileEmailChanged(this.email);

  @override
  List<Object> get props => [email];
}

class ProfileAgeChanged extends ProfileEvent {
  final String age;

  const ProfileAgeChanged(this.age);

  @override
  List<Object> get props => [age];
}

class ProfileGenderChanged extends ProfileEvent {
  final String gender;

  const ProfileGenderChanged(this.gender);

  @override
  List<Object> get props => [gender];
}

class ProfileSubmitted extends ProfileEvent {
  final String name;
  final String email;
  final String age;
  final String gender;
  final String password;

  const ProfileSubmitted({
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.password,
  });

  @override
  List<Object> get props => [name, email, age, gender, password];
}