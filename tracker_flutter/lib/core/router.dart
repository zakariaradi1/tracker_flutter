import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/pages/auth/login_page.dart';
import '../presentation/pages/auth/register_page.dart';
import '../presentation/pages/dashboard/dashboard_page.dart';
import '../presentation/pages/fuel/add_fuel_page.dart';
import '../presentation/pages/vehicule/vehicles_list_page.dart';
import '../presentation/pages/vehicule/add_vehicle_page.dart';
import '../presentation/pages/maintenance/add_maintenance_page.dart';
import '../presentation/pages/maintenance/maintenance_history_page.dart';
import '../presentation/providers/providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // On écoute le changement d'état d'authentification
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/dashboard',
    // Cette ligne est cruciale : elle force le routeur à réévaluer la redirection
    // quand l'état d'authentification change.
    refreshListenable: AuthRefreshNotifier(FirebaseAuth.instance),
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      // Si l'utilisateur n'est pas connecté et n'est pas sur une page d'auth -> go login
      if (user == null && !loggingIn) return '/login';
      
      // Si l'utilisateur est connecté et essaie d'aller sur login/register -> go dashboard
      if (user != null && loggingIn) return '/dashboard';
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/vehicles',
        builder: (context, state) => const VehiclesListPage(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const AddVehiclePage(),
          ),
        ],
      ),
      GoRoute(
        path: '/fuel/add',
        builder: (context, state) {
          final vehicleId = state.uri.queryParameters['vehicleId'] ?? '';
          return AddFuelPage(vehicleId: vehicleId);
        },
      ),
      GoRoute(
        path: '/maintenance/add',
        builder: (context, state) {
          final vehicleId = state.uri.queryParameters['vehicleId'] ?? '';
          return AddMaintenancePage(vehicleId: vehicleId);
        },
      ),
      GoRoute(
        path: '/maintenance/history',
        builder: (context, state) {
          final vehicleId = state.uri.queryParameters['vehicleId'] ?? '';
          return MaintenanceHistoryPage(vehicleId: vehicleId);
        },
      ),
    ],
  );
});

// Petit utilitaire pour notifier GoRouter des changements Firebase
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(FirebaseAuth auth) {
    auth.authStateChanges().listen((user) {
      notifyListeners();
    });
  }
}
