import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/failures/auth_failure.dart';
import '../../../../core/logging/app_logger.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _client;

  AuthRepositoryImpl(this._client);

  @override
  Future<void> sendOtp(String phoneNumber) async {
    try {
      await _client.auth.signInWithOtp(
        phone: phoneNumber,
        shouldCreateUser: true,
        channel: OtpChannel.sms,
      );
    } on AuthException catch (e) {
      appLogger.error('AuthException sending OTP', e);
      _mapAuthExceptionToFailure(e);
    } catch (e, st) {
      appLogger.error('Unknown error sending OTP', e, st);
      if (e.toString().contains('SocketException') || e.toString().contains('ClientException')) throw NetworkFailure();
      throw UnknownAuthFailure(e);
    }
  }

  @override
  Future<void> verifyOtp(String phoneNumber, String otp) async {
    try {
      await _client.auth.verifyOTP(
        phone: phoneNumber,
        token: otp,
        type: OtpType.sms,
      );
    } on AuthException catch (e) {
      appLogger.error('AuthException verifying OTP', e);
      _mapAuthExceptionToFailure(e);
    } catch (e, st) {
      appLogger.error('Unknown error verifying OTP', e, st);
      throw UnknownAuthFailure(e);
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  void _mapAuthExceptionToFailure(AuthException e) {
    final msg = e.message.toLowerCase();

    if (e.code == 'phone_provider_disabled' || msg.contains('unsupported phone provider')) {
      throw PhoneLoginDisabledFailure();
    }

    if (e.statusCode == '429' || msg.contains('rate limit')) {
      throw RateLimitedFailure();
    }
    
    if (msg.contains('invalid login credentials') || msg.contains('invalid otp') || msg.contains('token has expired') || msg.contains('otp expired')) {
      // Supabase sometimes says "Token has expired or is invalid"
      if (msg.contains('expired')) {
        throw ExpiredOtpFailure();
      }
      throw InvalidOtpFailure();
    }
    
    if (msg.contains('phone')) {
      throw InvalidPhoneFailure();
    }

    if (msg.contains('sms')) {
      throw SmsDeliveryFailure();
    }

    if (msg.contains('network') || msg.contains('timeout') || msg.contains('socket')) {
      throw NetworkFailure();
    }

    throw UnknownAuthFailure(e);
  }
}
