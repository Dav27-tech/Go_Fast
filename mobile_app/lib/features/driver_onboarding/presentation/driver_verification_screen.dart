import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../application/driver_onboarding_controller.dart';
import '../domain/driver_onboarding_models.dart';

class DriverVerificationStatusCard extends StatelessWidget {
  const DriverVerificationStatusCard({super.key, required this.info});
  final DriverVerificationInfo info;

  @override
  Widget build(BuildContext context) {
    final (title, detail, color, icon) = switch (info.state) {
      DriverVerificationState.incompleteApplication => (
        'Dossier incomplet',
        'Votre compte chauffeur est créé. Un administrateur devra approuver votre dossier avant toute activité chauffeur; l’API ne permet pas encore d’envoyer les informations et documents.',
        AppColors.warning,
        Icons.edit_document,
      ),
      DriverVerificationState.documentsAwaitingSubmission => (
        'Documents à soumettre',
        'Des documents doivent être ajoutés avant de pouvoir transmettre le dossier.',
        AppColors.warning,
        Icons.upload_file_outlined,
      ),
      DriverVerificationState.pendingReview => (
        'En attente de vérification',
        'Le serveur indique que le dossier a été transmis et attend la revue d’un administrateur.',
        AppColors.primary,
        Icons.hourglass_top,
      ),
      DriverVerificationState.approved => (
        'Chauffeur approuvé',
        'Le serveur confirme que votre profil chauffeur est approuvé.',
        AppColors.success,
        Icons.verified_outlined,
      ),
      DriverVerificationState.rejected => (
        'Demande refusée',
        'Le serveur indique que la demande a été refusée.',
        AppColors.error,
        Icons.gpp_bad_outlined,
      ),
      DriverVerificationState.resubmissionRequired => (
        'Corrections demandées',
        'Le serveur indique que des corrections sont nécessaires avant une nouvelle soumission.',
        AppColors.warning,
        Icons.edit_note,
      ),
    };
    final background = switch (info.state) {
      DriverVerificationState.approved => AppColors.successSurface,
      DriverVerificationState.rejected => AppColors.errorSurface,
      DriverVerificationState.pendingReview => AppColors.infoSurface,
      _ => AppColors.warningSurface,
    };

    return GoFastCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: color),
                    ),
                    const SizedBox(height: 5),
                    Text(detail, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          if (info.rejectionReason?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 14),
            Text(
              'Message de l’équipe GOFAST',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              info.rejectionReason!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (info.reviewedAt != null) ...[
            const SizedBox(height: 10),
            Text(
              'Mis à jour le ${_formatDate(info.reviewedAt!)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class DriverVerificationScreen extends ConsumerWidget {
  const DriverVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(driverOnboardingControllerProvider).verification;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vérification chauffeur'),
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'État de votre dossier',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Seul un état retourné par le serveur peut confirmer l’examen ou l’approbation.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  DriverVerificationStatusCard(info: info),
                  const SizedBox(height: 18),
                  if (info.state != DriverVerificationState.approved)
                    GoFastSecondaryButton(
                      label: 'Voir les informations et documents',
                      onPressed: () => context.pop(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
