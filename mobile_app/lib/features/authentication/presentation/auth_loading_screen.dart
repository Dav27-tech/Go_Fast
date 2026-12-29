import 'package:flutter/material.dart';

import '../../../core/widgets/gofast_ui.dart';

class AuthLoadingScreen extends StatelessWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: GoFastLoadingIndicator(label: 'Vérification de votre session…'),
    ),
  );
}
