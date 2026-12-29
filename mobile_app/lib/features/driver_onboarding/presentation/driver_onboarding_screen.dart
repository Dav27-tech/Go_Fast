import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../application/driver_onboarding_controller.dart';
import '../domain/driver_onboarding_models.dart';
import '../domain/driver_onboarding_repository.dart';
import 'driver_verification_screen.dart';

class DriverOnboardingScreen extends ConsumerStatefulWidget {
  const DriverOnboardingScreen({super.key});

  @override
  ConsumerState<DriverOnboardingScreen> createState() =>
      _DriverOnboardingScreenState();
}

class _DriverOnboardingScreenState
    extends ConsumerState<DriverOnboardingScreen> {
  final _picker = ImagePicker();
  final _nationalIdController = TextEditingController();
  final _licenceNumberController = TextEditingController();
  final _licenceExpiryController = TextEditingController();
  final _plateController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _colourController = TextEditingController();
  String? _vehicleType;
  int _step = 0;
  bool _sending = false;

  @override
  void dispose() {
    _nationalIdController.dispose();
    _licenceNumberController.dispose();
    _licenceExpiryController.dispose();
    _plateController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _colourController.dispose();
    super.dispose();
  }

  String get _stepTitle => switch (_step) {
    0 => 'Informations chauffeur',
    1 => 'Documents de vérification',
    _ => 'État du dossier',
  };

  Future<void> _pickFile(DriverDocumentType type) async {
    try {
      final file = await FilePicker.pickFile(type: FileType.any);
      if (file == null) return;
      final extension = (file.extension ?? file.name.split('.').last)
          .toLowerCase();
      final size = await file.length();
      if (size == null) {
        ref
            .read(driverOnboardingControllerProvider.notifier)
            .setDocumentError(
              type,
              'Impossible de lire les informations de ce fichier.',
            );
        return;
      }
      final validationError = DriverDocumentPolicy.validate(
        type: type,
        extension: extension,
        sizeBytes: size,
      );
      if (validationError != null) {
        ref
            .read(driverOnboardingControllerProvider.notifier)
            .setDocumentError(type, validationError);
        return;
      }
      final path = file.path;
      if (path == null) {
        ref
            .read(driverOnboardingControllerProvider.notifier)
            .setDocumentError(
              type,
              'Impossible d’ouvrir ce fichier sur cet appareil.',
            );
        return;
      }
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .selectDocument(
            type,
            LocalDriverDocument(
              name: file.name,
              path: path,
              sizeBytes: size,
              extension: extension,
            ),
          );
    } catch (_) {
      if (!mounted) return;
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setDocumentError(
            type,
            'La sélection du fichier a échoué. Réessayez.',
          );
    }
  }

  Future<void> _capturePhoto(DriverDocumentType type) async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 88,
        maxWidth: 2200,
      );
      if (photo == null) return;
      final size = await photo.length();
      final extension = photo.name.split('.').last.toLowerCase();
      final validationError = DriverDocumentPolicy.validate(
        type: type,
        extension: extension,
        sizeBytes: size,
      );
      if (validationError != null) {
        ref
            .read(driverOnboardingControllerProvider.notifier)
            .setDocumentError(type, validationError);
        return;
      }
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .selectDocument(
            type,
            LocalDriverDocument(
              name: photo.name,
              path: photo.path,
              sizeBytes: size,
              extension: extension,
            ),
          );
    } catch (_) {
      if (!mounted) return;
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setDocumentError(
            type,
            'La prise de photo a échoué. Vérifiez l’accès à la caméra puis réessayez.',
          );
    }
  }

  Future<void> _uploadDocument(
    DriverDocumentType type,
    LocalDriverDocument? document,
  ) async {
    if (document == null) {
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setDocumentError(
            type,
            'Ajoutez ce document avant de demander son envoi.',
          );
      return;
    }
    try {
      await ref
          .read(driverOnboardingRepositoryProvider)
          .uploadDocument(type, document);
    } on DriverOnboardingUnavailableException catch (error) {
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setDocumentError(type, '$error Aucun fichier n’a été transmis.');
    } catch (_) {
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setDocumentError(
            type,
            'Échec de l’envoi. Le document reste uniquement sur cet appareil.',
          );
    }
  }

  Future<void> _submitApplication() async {
    final state = ref.read(driverOnboardingControllerProvider);
    final missing = DriverDocumentType.values
        .where(
          (type) =>
              type.requiredByProject && !state.documents.containsKey(type),
        )
        .toList();
    if (missing.isNotEmpty) {
      final missingNames = missing.map((type) => type.title).join(', ');
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setGeneralError('Documents manquants : $missingNames.');
      return;
    }
    setState(() => _sending = true);
    try {
      final repository = ref.read(driverOnboardingRepositoryProvider);
      await repository.saveDriverInformation(_informationDraft());
      for (final entry in state.documents.entries) {
        await repository.uploadDocument(entry.key, entry.value);
      }
      await repository.submitApplication();
    } on DriverOnboardingUnavailableException catch (error) {
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setGeneralError(
            '$error Les informations n’ont pas été enregistrées, aucun document n’a été envoyé et le statut reste inchangé.',
          );
    } catch (_) {
      ref
          .read(driverOnboardingControllerProvider.notifier)
          .setGeneralError(
            'Échec de l’envoi. Aucun document n’a été confirmé par le serveur.',
          );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  DriverInformationDraft _informationDraft() {
    DateTime? expiry;
    final dateParts = _licenceExpiryController.text.split('/');
    if (dateParts.length == 3) {
      expiry = DateTime.tryParse(
        '${dateParts[2]}-${dateParts[1]}-${dateParts[0]}',
      );
    }
    String? optionalValue(TextEditingController controller) =>
        controller.text.trim().isEmpty ? null : controller.text.trim();
    return DriverInformationDraft(
      nationalIdNumber: optionalValue(_nationalIdController),
      licenceNumber: optionalValue(_licenceNumberController),
      licenceExpiry: expiry,
      vehicleType: _vehicleType,
      plateNumber: optionalValue(_plateController),
      make: optionalValue(_makeController),
      model: optionalValue(_modelController),
      colour: optionalValue(_colourController),
    );
  }

  Future<void> _chooseLicenceExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: 'Date d’expiration du permis',
    );
    if (picked == null) return;
    _licenceExpiryController.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(driverOnboardingControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dossier chauffeur'),
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: _step == 0
              ? () => context.go('/')
              : () => setState(() => _step--),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            tooltip: 'État du dossier',
            onPressed: () => context.push('/onboarding/driver/status'),
            icon: const Icon(Icons.fact_check_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth < 360 ? 16.0 : 24.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StepProgress(currentStep: _step),
                      const SizedBox(height: 20),
                      Text(
                        _stepTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _step == 0
                            ? 'Votre téléphone a été vérifié. Les informations suivent le dossier de projet, mais restent temporaires : le serveur ne permet pas encore de les enregistrer.'
                            : _step == 1
                            ? 'Les fichiers restent sur cet appareil. Le serveur GOFAST ne propose pas encore leur envoi.'
                            : 'Ce statut vient de la réponse d’inscription. Il ne signifie pas que des documents ont été envoyés ou examinés.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_step == 0) ...[
                        const SizedBox(height: 18),
                        DriverVerificationStatusCard(info: state.verification),
                        ..._buildInformationForm(state),
                      ],
                      if (_step == 1) ..._buildDocuments(state),
                      if (_step == 2) ...[
                        const SizedBox(height: 20),
                        DriverVerificationStatusCard(info: state.verification),
                      ],
                      const SizedBox(height: 20),
                      if (_step == 0)
                        GoFastPrimaryButton(
                          label: 'Continuer vers les documents',
                          onPressed: () => setState(() => _step = 1),
                        )
                      else if (_step == 1) ...[
                        if (state.generalError != null) ...[
                          GoFastErrorMessage(message: state.generalError!),
                          const SizedBox(height: 12),
                        ],
                        GoFastPrimaryButton(
                          label: 'Soumettre le dossier',
                          loading: _sending,
                          onPressed: _submitApplication,
                        ),
                      ] else
                        GoFastSecondaryButton(
                          label: 'Revenir aux documents',
                          onPressed: () => setState(() => _step = 1),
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

  List<Widget> _buildInformationForm(DriverOnboardingState state) => [
    const SizedBox(height: 20),
    GoFastCard(child: _PersonalInfoSummary(info: state.personalInformation)),
    const SizedBox(height: 18),
    Text(
      'Informations du chauffeur',
      style: Theme.of(context).textTheme.titleMedium,
    ),
    const SizedBox(height: 10),
    TextField(
      controller: _nationalIdController,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Numéro de pièce d’identité',
        helperText: 'Facultatif tant que le serveur ne définit pas ses règles.',
      ),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _licenceNumberController,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Numéro de permis',
        helperText: 'Facultatif tant que le serveur ne définit pas ses règles.',
      ),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _licenceExpiryController,
      readOnly: true,
      onTap: _chooseLicenceExpiry,
      decoration: const InputDecoration(
        labelText: 'Expiration du permis',
        hintText: 'Choisir une date',
        suffixIcon: Icon(Icons.calendar_month_outlined),
      ),
    ),
    const SizedBox(height: 22),
    Text('Véhicule', style: Theme.of(context).textTheme.titleMedium),
    const SizedBox(height: 5),
    Text(
      'Les informations prévues par le projet ne sont pas encore enregistrables par l’API.',
      style: Theme.of(context).textTheme.bodySmall,
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(
      initialValue: _vehicleType,
      decoration: const InputDecoration(labelText: 'Type de véhicule'),
      items: const [
        DropdownMenuItem(value: 'moto', child: Text('Moto-taxi')),
        DropdownMenuItem(value: 'taxi', child: Text('Taxi')),
      ],
      onChanged: (value) => setState(() => _vehicleType = value),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _plateController,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(labelText: 'Plaque d’immatriculation'),
    ),
    const SizedBox(height: 12),
    Row(
      children: [
        Expanded(
          child: TextField(
            controller: _makeController,
            decoration: const InputDecoration(labelText: 'Marque'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _modelController,
            decoration: const InputDecoration(labelText: 'Modèle'),
          ),
        ),
      ],
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _colourController,
      decoration: const InputDecoration(labelText: 'Couleur'),
    ),
  ];

  List<Widget> _buildDocuments(DriverOnboardingState state) => [
    const SizedBox(height: 18),
    const GoFastCard(
      child: Text(
        'Les fichiers serviront au dossier chauffeur. Dans cette version, ils restent sur cet appareil et aucun envoi n’est effectué. L’accès à la caméra est demandé uniquement lorsque vous choisissez de prendre une photo.',
      ),
    ),
    const SizedBox(height: 14),
    for (final type in DriverDocumentType.values) ...[
      _DriverDocumentCard(
        type: type,
        document: state.documents[type],
        error: state.documentErrors[type],
        onChoose: () => _pickFile(type),
        onCapture: () => _capturePhoto(type),
        onReplace: () => _pickFile(type),
        onRemove: () => ref
            .read(driverOnboardingControllerProvider.notifier)
            .removeDocument(type),
        onUpload: () => _uploadDocument(type, state.documents[type]),
      ),
      const SizedBox(height: 12),
    ],
    const SizedBox(height: 4),
    Text(
      'Formats acceptés : JPG, JPEG, PNG, WEBP, HEIC ou PDF (pas de PDF pour le selfie). Taille maximale : 10 Mo par fichier.',
      style: Theme.of(context).textTheme.bodySmall,
    ),
  ];
}

class _PersonalInfoSummary extends StatelessWidget {
  const _PersonalInfoSummary({this.info});
  final DriverPersonalInformation? info;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.verified_outlined, color: AppColors.success),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              info?.fullName ?? 'Compte créé et téléphone vérifié',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (info != null) ...[
              const SizedBox(height: 3),
              Text(info!.phone, style: Theme.of(context).textTheme.bodyMedium),
              Text(
                'Langue : ${info!.language == 'fr' ? 'français' : info!.language}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.currentStep});
  final int currentStep;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var index = 0; index < 3; index++) ...[
        if (index > 0)
          Expanded(
            child: Container(
              height: 2,
              color: index <= currentStep
                  ? AppColors.primary
                  : AppColors.border,
            ),
          ),
        CircleAvatar(
          radius: 15,
          backgroundColor: index <= currentStep
              ? AppColors.primary
              : AppColors.border,
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ],
  );
}

class _DriverDocumentCard extends StatelessWidget {
  const _DriverDocumentCard({
    required this.type,
    required this.document,
    required this.error,
    required this.onChoose,
    required this.onCapture,
    required this.onReplace,
    required this.onRemove,
    required this.onUpload,
  });

  final DriverDocumentType type;
  final LocalDriverDocument? document;
  final String? error;
  final VoidCallback onChoose;
  final VoidCallback onCapture;
  final VoidCallback onReplace;
  final VoidCallback onRemove;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) => GoFastCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    type.explanation,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GoFastStatusIndicator(
              label: type.requiredByProject ? 'Requis' : 'À confirmer',
              status: type.requiredByProject
                  ? GoFastStatus.info
                  : GoFastStatus.neutral,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (document != null) ...[
          _LocalFilePreview(document: document!),
          const SizedBox(height: 8),
          Text(
            'Sélectionné sur cet appareil · pas encore envoyé',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: onReplace,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Remplacer'),
              ),
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Retirer'),
              ),
              TextButton.icon(
                onPressed: onUpload,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: const Text('Envoyer'),
              ),
            ],
          ),
        ] else ...[
          Text(
            'À fournir',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                onPressed: onChoose,
                icon: const Icon(Icons.attach_file),
                label: const Text('Choisir un fichier'),
              ),
              OutlinedButton.icon(
                onPressed: onCapture,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(
                  type == DriverDocumentType.selfie
                      ? 'Prendre un selfie'
                      : 'Photographier',
                ),
              ),
            ],
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 4),
          GoFastErrorMessage(message: error!),
        ],
      ],
    ),
  );
}

class _LocalFilePreview extends StatelessWidget {
  const _LocalFilePreview({required this.document});
  final LocalDriverDocument document;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        if (document.isImage)
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.file(
              File(document.path),
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const _FileIcon(),
            ),
          )
        else
          const _FileIcon(),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                document.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 3),
              Text(
                '${(document.sizeBytes / (1024 * 1024)).toStringAsFixed(1)} Mo',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _FileIcon extends StatelessWidget {
  const _FileIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      color: AppColors.infoSurface,
      borderRadius: BorderRadius.circular(7),
    ),
    child: const Icon(
      Icons.description_outlined,
      color: AppColors.primary,
      size: 30,
    ),
  );
}
