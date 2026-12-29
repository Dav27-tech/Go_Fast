import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:mobile_app/app/app.dart';
import 'package:mobile_app/app/router/app_router.dart';
import 'package:mobile_app/features/authentication/application/auth_providers.dart';
import 'package:mobile_app/features/authentication/domain/auth_models.dart';
import 'package:mobile_app/core/location/location_providers.dart';
import 'package:mobile_app/core/location/location_service.dart';
import 'package:mobile_app/core/location/gofast_map_view.dart';

void main() {
  testWidgets('shows the French welcome screen on a compact phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(null)),
        ],
        child: const GoFastApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue chez GOFAST'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);
  });

  testWidgets('shows the welcome screen on a large phone', (tester) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(null)),
        ],
        child: const GoFastApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('J’ai déjà un compte'), findsOneWidget);
  });

  testWidgets('redirects a passenger away from the driver route', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'p1',
              fullName: 'Amani',
              role: AccountRole.passenger,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('/driver');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Où souhaitez-vous aller ?'), findsOneWidget);
    expect(find.text('Espace chauffeur'), findsNothing);
  });

  testWidgets('routes a driver into the driver experience', (tester) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'd1',
              fullName: 'Amani',
              role: AccountRole.driver,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Espace chauffeur'), findsOneWidget);
    expect(find.text('Disponibilité'), findsOneWidget);
    expect(find.text('Approuvé'), findsNothing);
    expect(find.text('Performance et revenus'), findsOneWidget);
    expect(find.text('Statut indisponible'), findsOneWidget);
  });

  testWidgets('driver tabs show unavailable real-data states', (tester) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'd1',
              fullName: 'Amani',
              role: AccountRole.driver,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/driver/trips');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Demandes entrantes'), findsOneWidget);
    expect(
      find.text(
        'Aucune demande réelle n’est disponible. Accepter ou refuser une course sera activé avec l’API.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Revenus'));
    await tester.pumpAndSettle();
    expect(find.text('Montant indisponible'), findsNWidgets(2));
    expect(find.textContaining('CDF 0'), findsNothing);
  });

  testWidgets('driver home and tabs remain usable on a compact phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'd1',
              fullName: 'Amani',
              role: AccountRole.driver,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/driver');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, Amani'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Demandes entrantes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('driver profile uses shared editable account fields', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'd1',
              fullName: 'Amani',
              role: AccountRole.driver,
              phone: '+243991234567',
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/driver/profile');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Compte chauffeur'), findsOneWidget);
    expect(find.text('Véhicule'), findsOneWidget);
    expect(find.text('Numéro de téléphone'), findsOneWidget);
  });

  testWidgets('passenger home is personalized and has no fabricated drivers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = _containerForPassenger();
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, Amani'), findsOneWidget);
    expect(find.text('Préparer une course'), findsOneWidget);
    expect(find.text('Moto-taxi'), findsOneWidget);
    expect(find.text('Taxi'), findsOneWidget);
    expect(
      find.text('Aucun véhicule proche n’est affiché sans données réelles.'),
      findsOneWidget,
    );
  });

  testWidgets('passenger home remains readable on a wide screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = _containerForPassenger();
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bonjour, Amani'), findsOneWidget);
    expect(find.text('Courses récentes'), findsOneWidget);
  });

  testWidgets('passenger tabs open history and profile', (tester) async {
    final container = _containerForPassenger();
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mes courses'));
    await tester.pumpAndSettle();
    expect(
      find.text('L’historique des courses n’est pas encore disponible.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    expect(find.text('Informations personnelles'), findsOneWidget);
    expect(find.text('Numéro de téléphone'), findsOneWidget);
    expect(find.text('User ID'), findsNothing);
  });

  testWidgets('ride preparation stops without creating a backend request', (
    tester,
  ) async {
    final container = _containerForPassenger();
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Préparer une course'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Place de l’Indépendance',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Virunga');
    await tester.ensureVisible(find.text('Continuer'));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Moto-taxi'));
    await tester.tap(find.text('Moto-taxi'));
    await tester.ensureVisible(find.text('Continuer'));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Confirmer la demande'));
    await tester.tap(find.text('Confirmer la demande'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Aucune course n’a été créée.'), findsOneWidget);
  });

  testWidgets('ride preparation uses foreground location only after a tap', (
    tester,
  ) async {
    final location = _FakeLocationService(
      coordinate: const LocationCoordinate(latitude: -4.325, longitude: 15.322),
    );
    final container = _containerForPassenger(locationService: location);
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger/request');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(location.positionRequests, 0);
    expect(find.textContaining('utilisée uniquement'), findsOneWidget);
    await tester.tap(find.text('Utiliser ma position actuelle'));
    await tester.pumpAndSettle();
    expect(location.positionRequests, 1);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      '-4.325000, 15.322000',
    );
  });

  testWidgets('permanently denied location offers app settings', (
    tester,
  ) async {
    final location = _FakeLocationService(
      failure: const LocationFailure(
        LocationFailureReason.permissionPermanentlyDenied,
      ),
    );
    final container = _containerForPassenger(locationService: location);
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger/request');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Utiliser ma position actuelle'));
    await tester.pumpAndSettle();

    expect(find.textContaining('bloqué dans les réglages'), findsOneWidget);
    await tester.ensureVisible(
      find.text('Ouvrir les réglages de l’application'),
    );
    await tester.tap(find.text('Ouvrir les réglages de l’application'));
    await tester.pumpAndSettle();
    expect(location.appSettingsOpened, isTrue);
  });

  testWidgets('map surface explains missing provider configuration', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: GoFastMapView())),
      ),
    );
    expect(
      find.text(
        'Configurez MAP_TILE_URL et MAP_ATTRIBUTION pour afficher la carte.',
      ),
      findsOneWidget,
    );
    expect(find.byType(FlutterMap), findsNothing);
  });

  testWidgets('driver cannot open a passenger profile route', (tester) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'd1',
              fullName: 'Amani',
              role: AccountRole.driver,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(appRouterProvider).go('/passenger/profile');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Espace chauffeur'), findsOneWidget);
    expect(find.text('Informations personnelles'), findsNothing);
  });

  testWidgets('a route query cannot show a driver as approved', (tester) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuthController(null)),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('/onboarding/driver/status?verificationStatus=approved');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoFastApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('État de votre dossier'), findsOneWidget);
    expect(find.text('Dossier incomplet'), findsOneWidget);
    expect(find.text('Chauffeur approuvé'), findsNothing);
  });
}

ProviderContainer _containerForPassenger({LocationService? locationService}) =>
    ProviderContainer(
      overrides: [
        if (locationService != null)
          locationServiceProvider.overrideWithValue(locationService),
        authControllerProvider.overrideWith(
          () => _FakeAuthController(
            const AuthUser(
              id: 'p1',
              fullName: 'Amani Bahati',
              role: AccountRole.passenger,
              phone: '+243991234567',
            ),
          ),
        ),
      ],
    );

class _FakeLocationService implements LocationService {
  _FakeLocationService({this.coordinate, this.failure});
  final LocationCoordinate? coordinate;
  final LocationFailure? failure;
  int positionRequests = 0;
  bool appSettingsOpened = false;
  bool locationSettingsOpened = false;

  @override
  Future<LocationCoordinate> currentPosition() async {
    positionRequests++;
    if (failure != null) throw failure!;
    return coordinate!;
  }

  @override
  Future<void> openAppSettings() async => appSettingsOpened = true;

  @override
  Future<void> openLocationSettings() async => locationSettingsOpened = true;

  @override
  Stream<LocationCoordinate> foregroundPositionUpdates() =>
      const Stream.empty();
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._user);
  final AuthUser? _user;

  @override
  Future<AuthUser?> build() async => _user;
}
