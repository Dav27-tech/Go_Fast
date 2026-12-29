import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';
import 'location_service.dart';

/// Provider-neutral raster map. The tile URL and required attribution are
/// supplied by the selected provider at build time.
class GoFastMapView extends StatefulWidget {
  const GoFastMapView({
    super.key,
    this.height = 190,
    this.initialCenter,
    this.selectionEnabled = false,
    this.onCoordinateSelected,
    this.unconfiguredMessage =
        'Configurez MAP_TILE_URL et MAP_ATTRIBUTION pour afficher la carte.',
  });

  final double height;
  final LocationCoordinate? initialCenter;
  final bool selectionEnabled;
  final ValueChanged<LocationCoordinate>? onCoordinateSelected;
  final String unconfiguredMessage;

  @override
  State<GoFastMapView> createState() => _GoFastMapViewState();
}

class _GoFastMapViewState extends State<GoFastMapView> {
  final MapController _controller = MapController();
  bool _mapReady = false;
  String? _mapError;

  @override
  void didUpdateWidget(covariant GoFastMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final center = widget.initialCenter;
    if (_mapReady && center != null && center != oldWidget.initialCenter) {
      _controller.move(LatLng(center.latitude, center.longitude), 15);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tileUrl = AppConfig.resolvedMapTileUrl;
    final borderRadius = BorderRadius.circular(14);
    if (tileUrl == null) {
      return Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: borderRadius,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 150;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, size: compact ? 24 : 32),
                SizedBox(height: compact ? 4 : 8),
                Text(
                  compact
                      ? 'Carte indisponible : fournisseur non configuré.'
                      : widget.unconfiguredMessage,
                  textAlign: TextAlign.center,
                ),
                if (widget.selectionEnabled && !compact) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'La carte n’envoie aucune position tant qu’elle n’est pas configurée.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            );
          },
        ),
      );
    }
    final center = widget.initialCenter;
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: center == null
                    ? const LatLng(0, 0)
                    : LatLng(center.latitude, center.longitude),
                initialZoom: center == null ? 1 : 15,
                onMapReady: () {
                  _mapReady = true;
                  if (widget.initialCenter case final initialCenter?) {
                    _controller.move(
                      LatLng(initialCenter.latitude, initialCenter.longitude),
                      15,
                    );
                  }
                },
                onTap: widget.selectionEnabled
                    ? (_, point) => widget.onCoordinateSelected?.call(
                        LocationCoordinate(
                          latitude: point.latitude,
                          longitude: point.longitude,
                        ),
                      )
                    : null,
              ),
              children: [
                TileLayer(
                  urlTemplate: tileUrl,
                  userAgentPackageName: 'com.example.mobile_app',
                  errorTileCallback: (_, error, _) {
                    if (mounted && _mapError == null) {
                      setState(
                        () => _mapError = 'Impossible de charger les tuiles. Vérifiez le réseau et la configuration du fournisseur.',
                      );
                    }
                  },
                ),
                if (center != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(center.latitude, center.longitude),
                        width: 42,
                        height: 42,
                        child: const Icon(
                          Icons.location_pin,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                SimpleAttributionWidget(source: Text(AppConfig.mapAttribution)),
                if (widget.selectionEnabled)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: IgnorePointer(
                        child: Chip(
                          label: Text('Touchez la carte pour choisir'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (_mapError != null)
              Positioned.fill(
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: .92),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(_mapError!, textAlign: TextAlign.center),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
