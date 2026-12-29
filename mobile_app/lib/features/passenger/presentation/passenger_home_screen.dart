import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../../authentication/application/auth_providers.dart';
import '../domain/ride_request_models.dart';
import 'passenger_map_placeholder.dart';

class PassengerHomeScreen extends ConsumerWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    final name = user?.fullName.trim().split(RegExp(r'\s+')).first;
    return Scaffold(
      appBar: GoFastAppBar(
        title: 'GOFAST',
        showBrand: true,
        actions: [
          IconButton(
            tooltip: 'Ouvrir mon profil',
            onPressed: () => context.go('/passenger/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 360 ? 16.0 : 22.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(padding, 16, padding, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name == null || name.isEmpty
                            ? 'Bonjour'
                            : 'Bonjour, $name',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Où souhaitez-vous aller ?',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      GoFastCard(
                        onTap: () => context.go('/passenger/request'),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _LocationRow(
                              icon: Icons.my_location,
                              label: 'Lieu de départ',
                              hint: 'Choisir le départ',
                            ),
                            const Padding(
                              padding: EdgeInsets.only(left: 12),
                              child: SizedBox(
                                height: 18,
                                child: VerticalDivider(
                                  width: 1,
                                  color: AppColors.border,
                                ),
                              ),
                            ),
                            _LocationRow(
                              icon: Icons.location_on_outlined,
                              label: 'Destination',
                              hint: 'Où allez-vous ?',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      GoFastPrimaryButton(
                        label: 'Préparer une course',
                        icon: Icons.arrow_forward,
                        onPressed: () => context.go('/passenger/request'),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Choix du véhicule',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: _VehicleOption(
                              type: PassengerVehicleType.motorcycleTaxi,
                              icon: Icons.two_wheeler_outlined,
                              onTap: () =>
                                  context.go('/passenger/request?vehicle=moto'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _VehicleOption(
                              type: PassengerVehicleType.taxi,
                              icon: Icons.local_taxi_outlined,
                              onTap: () =>
                                  context.go('/passenger/request?vehicle=taxi'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const PassengerMapPlaceholder(height: 180),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Courses récentes',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/passenger/trips'),
                            child: const Text('Voir tout'),
                          ),
                        ],
                      ),
                      const GoFastCard(
                        child: GoFastEmptyState(
                          icon: Icons.route_outlined,
                          title: 'Vos courses apparaîtront ici',
                          description: 'L’historique sera disponible lorsque le service de courses sera connecté.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.icon,
    required this.label,
    required this.hint,
  });
  final IconData icon;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 21, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(hint, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
      const Icon(Icons.chevron_right, color: AppColors.textMuted),
    ],
  );
}

class _VehicleOption extends StatelessWidget {
  const _VehicleOption({
    required this.type,
    required this.icon,
    required this.onTap,
  });
  final PassengerVehicleType type;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GoFastCard(
    onTap: onTap,
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        Icon(icon, size: 26, color: AppColors.primary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(type.label, style: Theme.of(context).textTheme.labelLarge),
              Text(
                type.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
