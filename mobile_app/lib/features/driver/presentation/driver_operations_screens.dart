import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/location/gofast_map_view.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../../authentication/application/auth_providers.dart';
import '../../profile/presentation/account_profile_screen.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    return Scaffold(
      appBar: const GoFastAppBar(title: 'Espace chauffeur', showBrand: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: EdgeInsets.all(box.maxWidth < 360 ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour${user == null ? '' : ', ${user.fullName}'}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Votre espace de travail chauffeur.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    GoFastCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.power_settings_new, size: 26),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Disponibilité',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const Text('Statut indisponible'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Le service ne permet pas encore d’enregistrer votre statut en ligne ou hors ligne.',
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _showUnavailable(context),
                            icon: const Icon(Icons.power_settings_new),
                            label: const Text('Gérer ma disponibilité'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _UnavailablePanel(
                      title: 'Course en cours',
                      description:
                          'Aucune donnée de course active n’est disponible.',
                      icon: Icons.route_outlined,
                    ),
                    const SizedBox(height: 12),
                    const GoFastMapView(
                      height: 170,
                      unconfiguredMessage: 'La carte chauffeur attend la configuration du fournisseur et une position réelle.',
                    ),
                    const SizedBox(height: 12),
                    const _UnavailablePanel(
                      title: 'Demandes de course',
                      description: 'Les demandes apparaîtront ici lorsque le service de courses sera disponible.',
                      icon: Icons.notifications_none,
                    ),
                    const SizedBox(height: 12),
                    const _UnavailablePanel(
                      title: 'Performance et revenus',
                      description: 'Les statistiques et montants seront affichés à partir de données réelles.',
                      icon: Icons.insights_outlined,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/driver/profile'),
                      icon: const Icon(Icons.person_outline),
                      label: const Text('Profil et véhicule'),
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
}

class DriverTripsScreen extends StatelessWidget {
  const DriverTripsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _DriverSectionPage(
    title: 'Courses',
    children: [
      _UnavailablePanel(
        title: 'Course en cours',
        description: 'Les détails du passager, le trajet et la navigation seront disponibles via le service de courses.',
        icon: Icons.route_outlined,
      ),
      SizedBox(height: 12),
      _UnavailablePanel(
        title: 'Demandes entrantes',
        description: 'Aucune demande réelle n’est disponible. Accepter ou refuser une course sera activé avec l’API.',
        icon: Icons.notifications_none,
      ),
      SizedBox(height: 12),
      _UnavailablePanel(
        title: 'Historique',
        description:
            'L’historique chauffeur n’est pas encore exposé par le backend.',
        icon: Icons.history,
      ),
    ],
  );
}

class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _DriverSectionPage(
    title: 'Revenus',
    children: [
      _UnavailablePanel(
        title: 'Aujourd’hui',
        description: 'Montant indisponible',
        icon: Icons.today_outlined,
      ),
      SizedBox(height: 12),
      _UnavailablePanel(
        title: 'Cette semaine',
        description: 'Montant indisponible',
        icon: Icons.calendar_view_week_outlined,
      ),
      SizedBox(height: 12),
      _UnavailablePanel(
        title: 'Transactions',
        description: 'L’historique des transactions sera affiché lorsque le backend le fournira.',
        icon: Icons.receipt_long_outlined,
      ),
    ],
  );
}

class DriverProfileScreen extends StatelessWidget {
  const DriverProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const AccountProfileScreen(
    roleLabel: 'Compte chauffeur',
    additionalContent: _UnavailablePanel(
      title: 'Véhicule',
      description: 'Les informations et la gestion du véhicule ne sont pas encore disponibles dans le backend.',
      icon: Icons.two_wheeler_outlined,
    ),
  );
}

class _DriverSectionPage extends StatelessWidget {
  const _DriverSectionPage({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: GoFastAppBar(title: title),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: EdgeInsets.all(box.maxWidth < 360 ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _UnavailablePanel extends StatelessWidget {
  const _UnavailablePanel({
    required this.title,
    required this.description,
    required this.icon,
  });
  final String title;
  final String description;
  final IconData icon;
  @override
  Widget build(BuildContext context) => GoFastCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(description),
              const SizedBox(height: 8),
              const GoFastStatusIndicator(
                label: 'Indisponible',
                status: GoFastStatus.neutral,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void _showUnavailable(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Disponibilité indisponible'),
      content: const Text(
        'Le backend GOFAST ne propose pas encore la gestion du statut chauffeur. Aucun changement n’a été enregistré.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
}
