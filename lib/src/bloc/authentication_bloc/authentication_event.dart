part of 'authentication_bloc.dart';

@immutable
abstract class AuthenticationEvent extends Equatable {}

class SignIn extends AuthenticationEvent {

  final String phoneNumber;
  SignIn({
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [phoneNumber];
}


