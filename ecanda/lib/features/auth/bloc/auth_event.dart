import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthStatusEvent extends AuthEvent {}

class SignInEvent extends AuthEvent {
  final String email;
  final String password;

  const SignInEvent({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class SignUpEvent extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final String phone;
  final String role;

  const SignUpEvent({
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
    required this.role,
  });

  @override
  List<Object?> get props => [email, password, name, phone, role];
}

class SignOutEvent extends AuthEvent {}

class UpdateProfileEvent extends AuthEvent {
  final String? name;
  final String? phone;
  final String? address;
  final String? photoUrl;

  const UpdateProfileEvent({
    this.name,
    this.phone,
    this.address,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [name, phone, address, photoUrl];
}
