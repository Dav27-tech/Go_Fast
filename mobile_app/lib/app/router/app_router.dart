import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/application/auth_providers.dart';
import '../../features/authentication/domain/auth_models.dart';
import '../../features/authentication/presentation/account_type_screen.dart';
import '../../features/authentication/presentation/auth_loading_screen.dart';
import '../../features/authentication/presentation/phone_screen.dart';
import '../../features/authentication/presentation/otp_screen.dart';
import '../../features/authentication/presentation/welcome_screen.dart';
import '../../features/passenger/presentation/passenger_home_screen.dart';
import '../../features/passenger/presentation/passenger_shell.dart';
import '../../features/passenger/presentation/passenger_trip_history_screen.dart';
import '../../features/passenger/presentation/ride_request_preparation_screen.dart';
import '../../features/passenger/domain/ride_request_models.dart';
import '../../features/profile/presentation/account_profile_screen.dart';
import '../../features/driver/presentation/driver_operations_screens.dart';
import '../../features/driver/presentation/driver_shell.dart';
import '../../features/driver_onboarding/presentation/driver_onboarding_screen.dart';
import '../../features/driver_onboarding/presentation/driver_verification_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final path = state.uri.path;
      if (auth.isLoading) {
        return path == '/loading' ? null : '/loading';
      }
      final user = auth.asData?.value;
      if (user != null) {
        final home = user.role == AccountRole.passenger
            ? '/passenger'
            : '/driver';
        if (path == '/loading' || path == '/' || path.startsWith('/auth/')) {
          return home;
        }
        if (path.startsWith('/onboarding/driver')) {
          return home;
        }
        if (path.startsWith('/passenger') &&
            user.role != AccountRole.passenger) {
          return home;
        }
        if (path.startsWith('/driver') && user.role != AccountRole.driver) {
          return home;
        }
        return null;
      }
      if (path == '/loading') {
        return '/';
      }
      if (path.startsWith('/passenger') || path.startsWith('/driver')) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const AuthLoadingScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/auth/register/type',
        builder: (context, state) => const AccountTypeScreen(),
      ),
      GoRoute(
        path: '/auth/register/:role',
        redirect: (context, state) =>
            state.pathParameters['role'] == 'passenger' ||
                state.pathParameters['role'] == 'driver'
            ? null
            : '/auth/register/type',
        builder: (context, state) => PhoneScreen(
          role: _roleFromPath(state.pathParameters['role']),
          isRegistration: true,
        ),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => PhoneScreen(
          isRegistration: false,
          registered: state.uri.queryParameters['registered'] == '1',
          registeredRole: state.uri.queryParameters['role'],
        ),
      ),
      GoRoute(
        path: '/auth/otp',
        builder: (context, state) => state.extra is OtpChallenge
            ? OtpScreen(challenge: state.extra! as OtpChallenge)
            : const AccountTypeScreen(),
      ),
      GoRoute(
        path: '/onboarding/driver',
        builder: (context, state) => const DriverOnboardingScreen(),
      ),
      GoRoute(
        path: '/onboarding/driver/status',
        builder: (context, state) => const DriverVerificationScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            PassengerShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/passenger',
            name: 'passenger-home',
            builder: (context, state) => const PassengerHomeScreen(),
          ),
          GoRoute(
            path: '/passenger/trips',
            name: 'passenger-trips',
            builder: (context, state) => const PassengerTripHistoryScreen(),
          ),
          GoRoute(
            path: '/passenger/profile',
            name: 'passenger-profile',
            builder: (context, state) =>
                const AccountProfileScreen(roleLabel: 'Compte passager'),
          ),
          GoRoute(
            path: '/passenger/request',
            name: 'passenger-ride-request',
            builder: (context, state) => RideRequestPreparationScreen(
              initialVehicle: switch (state.uri.queryParameters['vehicle']) {
                'moto' => PassengerVehicleType.motorcycleTaxi,
                'taxi' => PassengerVehicleType.taxi,
                _ => null,
              },
            ),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) =>
            DriverShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/driver',
            name: 'driver-home',
            builder: (context, state) => const DriverHomeScreen(),
          ),
          GoRoute(
            path: '/driver/trips',
            name: 'driver-trips',
            builder: (context, state) => const DriverTripsScreen(),
          ),
          GoRoute(
            path: '/driver/earnings',
            name: 'driver-earnings',
            builder: (context, state) => const DriverEarningsScreen(),
          ),
          GoRoute(
            path: '/driver/profile',
            name: 'driver-profile',
            builder: (context, state) => const DriverProfileScreen(),
          ),
        ],
      ),
    ],
  );
  ref.listen(authControllerProvider, (previous, next) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});

AccountRole _roleFromPath(String? value) =>
    value == 'driver' ? AccountRole.driver : AccountRole.passenger;
