import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:pinput/pinput.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_flow_state.dart';
import '../../domain/failures/auth_failure.dart';
import '../../../../core/theme/app_spacing.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Splash screen will just be a centered logo or progress indicator
    // AppAccessState handles redirecting out of it
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final PhoneController _phoneController = PhoneController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final phone = _phoneController.value;
      if (phone != null) {
        final internationalNumber = '+${phone.countryCode}${phone.nsn}';
        ref.read(authControllerProvider.notifier).sendOtp(internationalNumber);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is SendingOtp;

    ref.listen<AuthFlowState>(authControllerProvider, (previous, next) {
      if (next is OtpSent) {
        OtpVerifyRoute(phoneNumber: next.phoneNumber).push(context);
      } else if (next is AuthFlowFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_getErrorMessage(next.failure))),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Enter Phone Number')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('We will send you a one-time password to this mobile number.'),
              const SizedBox(height: AppSpacing.xl),
              PhoneFormField(
                controller: _phoneController,
                validator: PhoneValidator.compose([
                  PhoneValidator.required(errorText: "Phone number is required"),
                  PhoneValidator.validMobile(errorText: "Please enter a valid mobile number"),
                ]),
                countrySelectorNavigator: const CountrySelectorNavigator.dialog(),
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                ),
                isCountrySelectionEnabled: true,
                isCountryButtonPersistent: true,
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text('Send OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getErrorMessage(AuthFailure failure) {
    if (failure is RateLimitedFailure) return 'Too many requests. Please try again later.';
    if (failure is InvalidPhoneFailure) return 'Invalid phone number format.';
    if (failure is SmsDeliveryFailure) return 'Failed to deliver SMS.';
    if (failure is NetworkFailure) return 'Network error. Check your connection.';
    return 'An unknown error occurred. Please try again.';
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

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verify(String otp) {
    ref.read(authControllerProvider.notifier).verifyOtp(widget.phoneNumber, otp);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is VerifyingOtp;

    ref.listen<AuthFlowState>(authControllerProvider, (previous, next) {
      if (next is AuthFlowFailure) {
        _otpController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_getErrorMessage(next.failure))),
        );
      }
    });

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(fontSize: 20, color: Color.fromRGBO(30, 60, 87, 1), fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(color: const Color.fromRGBO(234, 239, 243, 1)),
        borderRadius: BorderRadius.circular(20),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Code sent to ${_maskPhoneNumber(widget.phoneNumber)}'),
            const SizedBox(height: AppSpacing.xl),
            Pinput(
              controller: _otpController,
              length: 6,
              defaultPinTheme: defaultPinTheme,
              onCompleted: (pin) {
                if (!isLoading) {
                  _verify(pin);
                }
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            if (isLoading)
               const Center(child: CircularProgressIndicator()),
            
            // Resend timer logic could go here based on OtpSent.resendAvailableAt
            // For brevity, we are just implementing the core input.
            if (authState is OtpSent && DateTime.now().isAfter(authState.resendAvailableAt))
               TextButton(
                 onPressed: () => ref.read(authControllerProvider.notifier).resendOtp(),
                 child: const Text('Resend OTP'),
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

  String _getErrorMessage(AuthFailure failure) {
    if (failure is RateLimitedFailure) return 'Too many requests. Please try again later.';
    if (failure is InvalidOtpFailure) return 'Invalid OTP code.';
    if (failure is ExpiredOtpFailure) return 'OTP code has expired.';
    if (failure is NetworkFailure) return 'Network error. Check your connection.';
    return 'An unknown error occurred. Please try again.';
  }
}

class AccountSuspendedScreen extends StatelessWidget {
  const AccountSuspendedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suspended')),
      body: const Center(child: Text('Your account has been suspended.')),
    );
  }
}



class StartupErrorScreen extends ConsumerWidget {
  final String error;
  const StartupErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Startup Error')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Error: $error', textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                // Invalidate providers to retry loading
                // (e.g. ref.invalidate(currentUserProvider))
              }, 
              child: const Text('Retry')
            )
          ],
        ),
      ),
    );
  }
}
