import 'package:flutter/material.dart';

import 'location_service.dart';

class LocationPurposeNotice extends StatelessWidget {
  const LocationPurposeNotice({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Votre position est utilisée uniquement pour proposer un lieu de départ quand vous le demandez. L’accès est limité à l’utilisation de l’application.',
    style: Theme.of(context).textTheme.bodySmall,
  );
}

class LocationFailureMessage extends StatelessWidget {
  const LocationFailureMessage({
    super.key,
    required this.failure,
    required this.onOpenSettings,
  });

  final LocationFailure failure;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final (message, action) = switch (failure.reason) {
      LocationFailureReason.servicesDisabled => (
        'Activez les services de localisation de votre appareil pour utiliser votre position.',
        'Ouvrir les réglages de localisation',
      ),
      LocationFailureReason.permissionDenied => (
        'L’accès à la position a été refusé. Vous pouvez saisir un lieu manuellement.',
        null,
      ),
      LocationFailureReason.permissionPermanentlyDenied => (
        'L’accès à la position est bloqué dans les réglages de l’application. Vous pouvez toujours saisir un lieu manuellement.',
        'Ouvrir les réglages de l’application',
      ),
      LocationFailureReason.timeout => (
        'La position prend trop de temps à répondre. Réessayez ou saisissez le lieu manuellement.',
        null,
      ),
      LocationFailureReason.unavailable => (
        'La position est momentanément indisponible. Vous pouvez saisir le lieu manuellement.',
        null,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: Theme.of(context).textTheme.bodySmall),
          if (action != null && onOpenSettings != null)
            TextButton(onPressed: onOpenSettings, child: Text(action)),
        ],
      ),
    );
  }
}
