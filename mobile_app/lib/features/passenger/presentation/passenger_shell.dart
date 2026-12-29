import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/gofast_ui.dart';

class PassengerShell extends StatelessWidget {
  const PassengerShell({
    super.key,
    required this.child,
    required this.location,
  });
  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = location.startsWith('/passenger/trips')
        ? 1
        : location.startsWith('/passenger/profile')
        ? 2
        : 0;
    return Scaffold(
      body: child,
      bottomNavigationBar: GoFastNavigationBar(
        index: selectedIndex,
        onSelect: (index) => context.go(switch (index) {
          0 => '/passenger',
          1 => '/passenger/trips',
          _ => '/passenger/profile',
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Mes courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
