import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../application/auth_providers.dart';
import '../domain/auth_models.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({
    super.key,
    required this.isRegistration,
    this.role,
    this.registered = false,
    this.registeredRole,
  });
  final bool isRegistration;
  final AccountRole? role;
  final bool registered;
  final String? registeredRole;

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _loading = false;
  bool _whatsappOptIn = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final phone = _normalizePhone(value ?? '');
    return RegExp(r'^\+[1-9]\d{1,14}$').hasMatch(phone)
        ? null
        : 'Saisissez un numéro valide au format international.';
  }

  String _normalizePhone(String value) {
    final trimmed = value.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (trimmed.startsWith('+')) return '+$digits';
    if (digits.startsWith('243')) return '+$digits';
    return '+243$digits';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_whatsappOptIn) {
      setState(
        () => _error =
            'Acceptez de recevoir le code de vérification par WhatsApp.',
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = ref.read(authControllerProvider.notifier);
      final phone = _normalizePhone(_phoneController.text);
      late final OtpRequestResult result;
      if (widget.isRegistration) {
        result = await auth.requestRegistrationOtp(
          RegistrationRequest(
            fullName: _nameController.text,
            phone: phone,
            role: widget.role!,
            whatsappOptIn: _whatsappOptIn,
          ),
        );
      } else {
        result = await auth.requestLoginOtp(
          LoginRequest(phone: phone, whatsappOptIn: _whatsappOptIn),
        );
      }
      if (!mounted) return;
      context.push(
        '/auth/otp',
        extra: OtpChallenge(
          phone: phone,
          isRegistration: widget.isRegistration,
          role: widget.role,
          fullName: widget.isRegistration ? _nameController.text.trim() : null,
          resendAfterSeconds: result.resendAfterSeconds,
          whatsappOptIn: _whatsappOptIn,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error =
            ApiException.fromError(error)?.message ??
            'Impossible de contacter le serveur. Réessayez.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isRegistration ? 'Vos coordonnées' : 'Connexion',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.isRegistration
                          ? 'Nous vous enverrons un code pour vérifier votre numéro.'
                          : 'Saisissez le numéro associé à votre compte GOFAST.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (widget.registered) ...[
                      const SizedBox(height: 16),
                      GoFastStatusIndicator(
                        label: widget.registeredRole == 'driver'
                            ? 'Compte chauffeur créé. Approbation administrateur requise avant connexion.'
                            : 'Compte créé. Connectez-vous pour continuer.',
                        status: widget.registeredRole == 'driver'
                            ? GoFastStatus.warning
                            : GoFastStatus.success,
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (widget.isRegistration) ...[
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Nom complet',
                          hintText: 'Amani Example',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Saisissez votre nom complet.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: const [],
                      decoration: const InputDecoration(
                        labelText: 'Numéro de téléphone',
                        hintText: '+243 991 234 567',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: _validatePhone,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _whatsappOptIn,
                      onChanged: _loading
                          ? null
                          : (value) => setState(() {
                              _whatsappOptIn = value ?? false;
                              if (_whatsappOptIn) _error = null;
                            }),
                      title: const Text(
                        'J’accepte de recevoir mon code de vérification GOFAST par WhatsApp.',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      GoFastErrorMessage(message: _error!),
                    ],
                    const SizedBox(height: 20),
                    GoFastPrimaryButton(
                      label: 'Recevoir un code',
                      loading: _loading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.isRegistration
                          ? 'Le code de vérification n’est jamais affiché dans l’application. En développement, consultez les journaux du serveur.'
                          : 'En développement, le code est disponible dans les journaux du serveur.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
