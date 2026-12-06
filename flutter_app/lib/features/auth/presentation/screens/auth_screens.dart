import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/providers/current_user_provider.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/failures/auth_failure.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_flow_state.dart';

String authErrorMessage(AuthFailure failure) {
  return switch (failure) {
    RateLimitedFailure() => 'Too many attempts. Please wait a minute and try again.',
    InvalidPhoneFailure() => 'That phone number is not valid.',
    InvalidOtpFailure() => 'That code is not correct.',
    ExpiredOtpFailure() => 'That code has expired. Request a new one.',
    SmsDeliveryFailure() => 'We could not send the SMS. Try again later.',
    NetworkFailure() => 'No connection. Check your internet and try again.',
    PhoneLoginDisabledFailure() => 'Phone login is not enabled on the server yet.',
    UnknownAuthFailure() => 'Something went wrong. Please try again.',
  };
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // AppAccessState redirects away from here once auth/profile are known.
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final PhoneController _phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.IN, nsn: ''),
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final phone = _phoneController.value;
    ref.read(authControllerProvider.notifier).sendOtp('+${phone.countryCode}${phone.nsn}');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is SendingOtp;

    ref.listen<AuthFlowState>(authControllerProvider, (previous, next) {
      // Only react while this screen is on top; resending from the OTP screen
      // must not push a second OTP screen.
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      if (next is OtpSent) {
        OtpVerifyRoute(phoneNumber: next.phoneNumber).push(context);
      } else if (next is AuthFlowFailure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authErrorMessage(next.failure))));
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),
                Icon(Icons.forum_rounded, size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text('Welcome to Arsh', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Enter your phone number. We will text you a one-time code.', textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.xl),
                PhoneFormField(
                  controller: _phoneController,
                  validator: PhoneValidator.compose([
                    PhoneValidator.required(context, errorText: 'Phone number is required'),
                    PhoneValidator.validMobile(context, errorText: 'Enter a valid mobile number'),
                  ]),
                  countrySelectorNavigator: const CountrySelectorNavigator.dialog(),
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  isCountrySelectionEnabled: true,
                  isCountryButtonPersistent: true,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Send code'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  const OtpVerifyScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final TextEditingController _otpController = TextEditingController();
  Timer? _ticker;
  int _secondsLeft = 60;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _ticker?.cancel();
    setState(() => _secondsLeft = 60);
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _verify(String otp) {
    ref.read(authControllerProvider.notifier).verifyOtp(widget.phoneNumber, otp);
  }

  Future<void> _resend() async {
    await ref.read(authControllerProvider.notifier).sendOtp(widget.phoneNumber);
    if (!mounted) return;
    if (ref.read(authControllerProvider) is OtpSent) {
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New code sent')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is VerifyingOtp || authState is SendingOtp;
    final scheme = Theme.of(context).colorScheme;

    ref.listen<AuthFlowState>(authControllerProvider, (previous, next) {
      if (next is AuthFlowFailure) {
        _otpController.clear();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authErrorMessage(next.failure))));
      }
    });

    final pinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: TextStyle(fontSize: 20, color: scheme.onSurface, fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Verify your number')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Enter the 6-digit code sent to ${_maskPhoneNumber(widget.phoneNumber)}', textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xl),
            Pinput(
              controller: _otpController,
              length: 6,
              autofocus: true,
              defaultPinTheme: pinTheme,
              focusedPinTheme: pinTheme.copyDecorationWith(border: Border.all(color: scheme.primary, width: 2)),
              onCompleted: (pin) {
                if (!isLoading) _verify(pin);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            if (isLoading) const Center(child: CircularProgressIndicator()),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: _secondsLeft > 0
                  ? Text('Resend code in ${_secondsLeft}s', style: TextStyle(color: scheme.onSurfaceVariant))
                  : TextButton(onPressed: isLoading ? null : _resend, child: const Text('Resend code')),
            ),
          ],
        ),
      ),
    );
  }

  String _maskPhoneNumber(String phone) {
    if (phone.length < 8) return phone;
    return '${phone.substring(0, 4)} ***** ${phone.substring(phone.length - 3)}';
  }
}

class AccountSuspendedScreen extends ConsumerWidget {
  const AccountSuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account unavailable')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Your account has been suspended.', textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: () => ref.read(supabaseClientProvider).auth.signOut(),
            child: const Text('Log out'),
          ),
        ]),
      ),
    );
  }
}

class StartupErrorScreen extends ConsumerWidget {
  final String error;
  const StartupErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Could not start')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('We could not load your account. Check your connection and try again.', textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(error, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () {
                ref.invalidate(authStateProvider);
                ref.invalidate(currentUserProvider);
              },
              child: const Text('Retry'),
            ),
            TextButton(
              onPressed: () => ref.read(supabaseClientProvider).auth.signOut(),
              child: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
