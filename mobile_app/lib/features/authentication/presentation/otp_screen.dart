import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../../driver_onboarding/application/driver_onboarding_controller.dart';
import '../../driver_onboarding/domain/driver_onboarding_models.dart';
import '../application/auth_providers.dart';
import '../domain/auth_models.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.challenge});
  final OtpChallenge challenge;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _codeController = TextEditingController();
  Timer? _timer;
  late int _resendCountdown;
  bool _loading = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _resendCountdown = widget.challenge.resendAfterSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_resendCountdown <= 0) return timer.cancel();
      setState(() => _resendCountdown--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _codeController.text;
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Saisissez les six chiffres du code reçu.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final request = OtpVerificationRequest(
        phone: widget.challenge.phone,
        code: code,
      );
      if (widget.challenge.isRegistration) {
        final created = await ref
            .read(authControllerProvider.notifier)
            .verifyRegistrationOtp(request);
        if (!mounted) return;
        final role = widget.challenge.role == AccountRole.driver
            ? 'driver'
            : 'passenger';
        if (role == 'driver') {
          final verification = DriverVerificationInfo.fromApi({
            'driverVerificationStatus': created.driverVerificationStatus,
          });
          ref
              .read(driverOnboardingControllerProvider.notifier)
              .beginApplication(
                verification,
                personalInformation: DriverPersonalInformation(
                  fullName: created.fullName,
                  phone: created.phone ?? widget.challenge.phone,
                  language: created.language,
                ),
              );
          context.go('/onboarding/driver');
        } else {
          context.go('/auth/login?registered=1&role=$role');
        }
      } else {
        await ref.read(authControllerProvider.notifier).verifyLoginOtp(request);
        if (!mounted) return;
        // Router redirect selects the server-confirmed role destination.
        context.go('/');
      }
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error =
            ApiException.fromError(error)?.message ??
            'Code invalide ou expiré. Vérifiez le code et réessayez.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      final auth = ref.read(authControllerProvider.notifier);
      late final OtpRequestResult result;
      if (widget.challenge.isRegistration) {
        result = await auth.requestRegistrationOtp(
          RegistrationRequest(
            fullName: widget.challenge.fullName!,
            phone: widget.challenge.phone,
            role: widget.challenge.role!,
            whatsappOptIn: widget.challenge.whatsappOptIn,
          ),
        );
      } else {
        result = await auth.requestLoginOtp(
          LoginRequest(
            phone: widget.challenge.phone,
            whatsappOptIn: widget.challenge.whatsappOptIn,
          ),
        );
      }
      if (!mounted) return;
      setState(() => _resendCountdown = result.resendAfterSeconds);
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Un nouveau code a été demandé.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error =
            ApiException.fromError(error)?.message ??
            'Impossible de demander un nouveau code.',
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Retour',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            constraints.maxWidth < 360 ? 18 : 24,
            18,
            constraints.maxWidth < 360 ? 18 : 24,
            28,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vérifiez votre numéro',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saisissez le code à six chiffres envoyé au ${widget.challenge.phone}.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  GoFastOtpField(
                    controller: _codeController,
                    errorText: _error,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                  const SizedBox(height: 18),
                  GoFastPrimaryButton(
                    label: 'Vérifier',
                    loading: _loading,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: _resendCountdown == 0 && !_resending
                          ? _resend
                          : null,
                      child: _resending
                          ? const Text('Demande en cours…')
                          : Text(
                              _resendCountdown > 0
                                  ? 'Renvoyer le code dans $_resendCountdown s'
                                  : 'Renvoyer le code',
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Le code expire après cinq minutes. En développement, il est visible uniquement dans les journaux du serveur.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
