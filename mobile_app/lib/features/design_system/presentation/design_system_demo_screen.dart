import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gofast_ui.dart';

class DesignSystemDemoScreen extends StatefulWidget {
  const DesignSystemDemoScreen({super.key});

  @override
  State<DesignSystemDemoScreen> createState() => _DesignSystemDemoScreenState();
}

class _DesignSystemDemoScreenState extends State<DesignSystemDemoScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  int _navigationIndex = 0;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const GoFastAppBar(
      title: 'GOFAST',
      showBrand: true,
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 16),
          child: Center(
            child: GoFastStatusIndicator(
              label: 'Aperçu',
              status: GoFastStatus.info,
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: GoFastNavigationBar(
      index: _navigationIndex,
      onSelect: (value) => setState(() => _navigationIndex = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Accueil',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Activité',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    ),
    body: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth < 360 ? 16.0 : 24.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Le design GOFAST',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Une base claire et cohérente pour vos déplacements.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    _Section(title: 'Actions'),
                    GoFastPrimaryButton(
                      label: 'Continuer',
                      icon: Icons.arrow_forward,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 10),
                    GoFastSecondaryButton(
                      label: 'Action secondaire',
                      icon: Icons.info_outline,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 24),
                    _Section(title: 'Champs et validation'),
                    GoFastPhoneField(controller: _phoneController),
                    const SizedBox(height: 12),
                    GoFastOtpField(controller: _otpController),
                    const SizedBox(height: 24),
                    _Section(title: 'Carte et statuts'),
                    GoFastCard(
                      child: Row(
                        children: [
                          const GoFastAvatar(name: 'Amani Bahati'),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Amani Bahati',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  'Compte passager',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const GoFastStatusIndicator(
                            label: 'Actif',
                            status: GoFastStatus.success,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        GoFastStatusIndicator(
                          label: 'En attente',
                          status: GoFastStatus.warning,
                        ),
                        GoFastStatusIndicator(
                          label: 'Information',
                          status: GoFastStatus.info,
                        ),
                        GoFastStatusIndicator(
                          label: 'Erreur',
                          status: GoFastStatus.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const GoFastErrorMessage(
                      message: 'La connexion est momentanément indisponible.',
                    ),
                    const SizedBox(height: 20),
                    GoFastCard(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.directions_bike_outlined,
                            color: AppColors.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vos trajets apparaîtront ici',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  'Retrouvez ici les informations utiles de votre compte.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Les interfaces passager et chauffeur partageront ces composants, avec des parcours et navigations distincts.',
                      style: Theme.of(context).textTheme.bodySmall,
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

class _Section extends StatelessWidget {
  const _Section({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}
