import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../application/passenger_providers.dart';
import '../domain/passenger_trip_models.dart';

class PassengerTripHistoryScreen extends ConsumerStatefulWidget {
  const PassengerTripHistoryScreen({super.key});

  @override
  ConsumerState<PassengerTripHistoryScreen> createState() =>
      _PassengerTripHistoryScreenState();
}

class _PassengerTripHistoryScreenState
    extends ConsumerState<PassengerTripHistoryScreen> {
  late Future<List<PassengerTripSummary>> _history;

  @override
  void initState() {
    super.initState();
    _history = ref.read(passengerTripHistoryRepositoryProvider).fetchHistory();
  }

  void _retry() {
    setState(() {
      _history = ref
          .read(passengerTripHistoryRepositoryProvider)
          .fetchHistory();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const GoFastAppBar(title: 'Mes courses'),
    body: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final padding = constraints.maxWidth < 360 ? 16.0 : 24.0;
          return FutureBuilder<List<PassengerTripSummary>>(
            future: _history,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const GoFastLoadingIndicator(
                  label: 'Chargement des courses…',
                );
              }
              if (snapshot.hasError) {
                final error = snapshot.error;
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: GoFastErrorMessage(
                        message:
                            error?.toString() ??
                            'Impossible de charger les courses.',
                        onRetry: _retry,
                      ),
                    ),
                  ),
                );
              }
              final trips = snapshot.data ?? const <PassengerTripSummary>[];
              if (trips.isEmpty) {
                return const GoFastEmptyState(
                  icon: Icons.route_outlined,
                  title: 'Aucune course',
                  description: 'Quand vous aurez effectué une course, elle apparaîtra ici.',
                );
              }
              return ListView.separated(
                padding: EdgeInsets.all(padding),
                itemCount: trips.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _TripHistoryCard(trip: trips[index]),
              );
            },
          );
        },
      ),
    ),
  );
}

class _TripHistoryCard extends StatelessWidget {
  const _TripHistoryCard({required this.trip});
  final PassengerTripSummary trip;

  @override
  Widget build(BuildContext context) => GoFastCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                trip.destination,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              trip.status,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${trip.pickup}  →  ${trip.destination}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (trip.date != null) ...[
          const SizedBox(height: 5),
          Text(
            '${trip.date!.day.toString().padLeft(2, '0')}/${trip.date!.month.toString().padLeft(2, '0')}/${trip.date!.year}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    ),
  );
}
