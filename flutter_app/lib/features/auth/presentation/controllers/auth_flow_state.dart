import '../../domain/failures/auth_failure.dart';

sealed class AuthFlowState {
  const AuthFlowState();
}

class AuthIdle extends AuthFlowState {}

class SendingOtp extends AuthFlowState {}

class OtpSent extends AuthFlowState {
  final String phoneNumber;
  final DateTime resendAvailableAt;

  const OtpSent({
    required this.phoneNumber,
    required this.resendAvailableAt,
  });
}

class VerifyingOtp extends AuthFlowState {}

class AuthFlowFailure extends AuthFlowState {
  final AuthFailure failure;
  const AuthFlowFailure(this.failure);
}
