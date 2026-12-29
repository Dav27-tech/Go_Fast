import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../../authentication/application/auth_providers.dart';
import '../../authentication/domain/auth_models.dart';

class AccountProfileScreen extends ConsumerStatefulWidget {
  const AccountProfileScreen({
    super.key,
    required this.roleLabel,
    this.additionalContent,
  });
  final String roleLabel;
  final Widget? additionalContent;
  @override
  ConsumerState<AccountProfileScreen> createState() =>
      _AccountProfileScreenState();
}

class _AccountProfileScreenState extends ConsumerState<AccountProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  String? _language;
  bool _saving = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).asData?.value;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _language = user?.language == 'en' ? 'en' : 'fr';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            UpdateProfileRequest(
              fullName: _nameController.text,
              language: _language ?? 'fr',
            ),
          );
      if (mounted) setState(() => _success = 'Votre profil a été mis à jour.');
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'La mise à jour du profil a échoué. Réessayez.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(authControllerProvider.notifier).logout();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).asData?.value;
    if (user == null) {
      return const Scaffold(
        body: SafeArea(
          child: GoFastLoadingIndicator(label: 'Chargement du profil…'),
        ),
      );
    }
    return Scaffold(
      appBar: const GoFastAppBar(title: 'Profil'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: EdgeInsets.all(box.maxWidth < 360 ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GoFastAvatar(name: user.fullName, size: 58),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.fullName,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(widget.roleLabel),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Informations personnelles',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nom complet',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Saisissez votre nom complet.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: ValueKey(user.phone),
                        initialValue: user.phone ?? '',
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Numéro de téléphone',
                          helperText: 'Le numéro ne peut pas être modifié ici.',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _language,
                        decoration: const InputDecoration(labelText: 'Langue'),
                        items: const [
                          DropdownMenuItem(
                            value: 'fr',
                            child: Text('Français'),
                          ),
                          DropdownMenuItem(value: 'en', child: Text('English')),
                        ],
                        onChanged: (value) => setState(() => _language = value),
                      ),
                      if (widget.additionalContent != null) ...[
                        const SizedBox(height: 18),
                        widget.additionalContent!,
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        GoFastErrorMessage(message: _error!),
                      ],
                      if (_success != null) ...[
                        const SizedBox(height: 14),
                        GoFastStatusIndicator(
                          label: _success!,
                          status: GoFastStatus.success,
                        ),
                      ],
                      const SizedBox(height: 18),
                      GoFastPrimaryButton(
                        label: 'Enregistrer',
                        loading: _saving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: 12),
                      GoFastSecondaryButton(
                        label: 'Se déconnecter',
                        icon: Icons.logout,
                        onPressed: _logout,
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
}
