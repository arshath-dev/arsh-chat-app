sealed class AuthFailure {
  const AuthFailure();
}

class InvalidPhoneFailure extends AuthFailure {}

class InvalidOtpFailure extends AuthFailure {}

class ExpiredOtpFailure extends AuthFailure {}

class RateLimitedFailure extends AuthFailure {}

class SmsDeliveryFailure extends AuthFailure {}

class NetworkFailure extends AuthFailure {}

/// Phone sign-in is switched off in the Supabase project (Auth > Providers > Phone).
class PhoneLoginDisabledFailure extends AuthFailure {}

class UnknownAuthFailure extends AuthFailure {
  final Object? error;
  const UnknownAuthFailure([this.error]);
}
