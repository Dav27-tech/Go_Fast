import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/gofast_ui.dart';

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Retour',
        onPressed: () => context.go('/'),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Créer votre compte',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Choisissez comment vous souhaitez utiliser GOFAST.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                _AccountOption(
                  title: 'Passager',
                  description: 'Trouver un taxi ou une moto-taxi.',
                  icon: Icons.person_outline,
                  onTap: () => context.go('/auth/register/passenger'),
                ),
                const SizedBox(height: 12),
                _AccountOption(
                  title: 'Chauffeur',
                  description: 'Créer un compte chauffeur. La validation de votre profil est requise avant de pouvoir vous connecter.',
                  icon: Icons.directions_bike_outlined,
                  onTap: () => context.go('/auth/register/driver'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _AccountOption extends StatelessWidget {
  const _AccountOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GoFastCard(
    onTap: onTap,
    padding: const EdgeInsets.all(18),
    child: Row(
      children: [
        Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(description, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}
