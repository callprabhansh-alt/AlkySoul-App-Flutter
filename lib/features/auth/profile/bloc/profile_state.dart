import 'package:equatable/equatable.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {
  final String name;
  final String email;
  final String age;
  final String gender;

  const ProfileInitial({
    this.name = '',
    this.email = '',
    this.age = '',
    this.gender = '',
  });

  @override
  List<Object> get props => [name, email, age, gender];
}

class ProfileValidating extends ProfileState {
  const ProfileValidating();
}

class ProfileValid extends ProfileState {
  final String name;
  final String email;
  final String age;
  final String gender;

  const ProfileValid({
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
  });

  @override
  List<Object> get props => [name, email, age, gender];
}

class ProfileInvalid extends ProfileState {
  final String errorMessage;
  final String name;
  final String email;
  final String age;
  final String gender;

  const ProfileInvalid({
    required this.errorMessage,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
  });

  @override
  List<Object> get props => [errorMessage, name, email, age, gender];
}

class ProfileSaving extends ProfileState {
  const ProfileSaving();
}

class ProfileSaved extends ProfileState {
  final String message;
  final Map<String, dynamic> userData;

  const ProfileSaved({
    required this.message,
    required this.userData,
  });

  @override
  List<Object> get props => [message, userData];
}

class ProfileSaveFailed extends ProfileState {
  final String error;

  const ProfileSaveFailed(this.error);

  @override
  List<Object> get props => [error];
}

class ProfileNavigateToSuccess extends ProfileState {
  final Map<String, dynamic> userData;

  const ProfileNavigateToSuccess({required this.userData});

  @override
  List<Object> get props => [userData];
}