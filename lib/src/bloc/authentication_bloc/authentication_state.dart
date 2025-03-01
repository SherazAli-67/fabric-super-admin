part of 'authentication_bloc.dart';

@immutable
abstract class AuthenticationState {}

class AuthenticationInitial extends AuthenticationState {}

class SigningIn extends AuthenticationState {}
class OTPSent extends AuthenticationState {
  final String verificationID;
  OTPSent({required this.verificationID});
}
class OTPSendingFailed extends AuthenticationState {
  final String message;
  OTPSendingFailed({required this.message});
}
class SignedIn extends AuthenticationState {
  final UserRequest userRequest;

  SignedIn({required this.userRequest});
}
class SignedUp extends AuthenticationState {}
class SignInError extends AuthenticationState {
  final String errorMessage;
  SignInError({required this.errorMessage});
}

class VerifyingOTP extends AuthenticationState{}