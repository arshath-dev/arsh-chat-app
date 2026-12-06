import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/failures/auth_failure.dart';
import '../../data/providers/auth_data_providers.dart';
import 'auth_flow_state.dart';

class AuthController extends Notifier<AuthFlowState> {
  @override
  AuthFlowState build() {
    return AuthIdle();
  }

  Future<void> sendOtp(String phoneNumber) async {
    state = SendingOtp();
    try {
      await ref.read(authRepositoryProvider).sendOtp(phoneNumber);
      // Rate limit cool-down typically 60 seconds
      state = OtpSent(
        phoneNumber: phoneNumber,
        resendAvailableAt: DateTime.now().add(const Duration(seconds: 60)),
      );
    } on AuthFailure catch (f) {
      state = AuthFlowFailure(f);
    }
  }

  Future<void> resendOtp() async {
    if (state is! OtpSent && state is! AuthFlowFailure) return;
    
    String? phone;
    if (state is OtpSent) {
      phone = (state as OtpSent).phoneNumber;
    } 
    // We ideally should retain the phone number in failure state too if it was an OTP verify failure,
    // but for simplicity, we just rely on the UI keeping the phone number to call sendOtp directly.
    
    if (phone != null) {
      await sendOtp(phone);
    }
  }

  Future<void> verifyOtp(String phoneNumber, String otp) async {
    state = VerifyingOtp();
    try {
      await ref.read(authRepositoryProvider).verifyOtp(phoneNumber, otp);
      // Upon success, the Supabase onAuthStateChange stream fires and updates AppAccessState globally.
      // We can just stay in VerifyingOtp or set to Idle since the router will kick in.
      state = AuthIdle();
    } on AuthFailure catch (f) {
      state = AuthFlowFailure(f);
    }
  }

  void reset() {
    state = AuthIdle();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthFlowState>(() {
  return AuthController();
});
