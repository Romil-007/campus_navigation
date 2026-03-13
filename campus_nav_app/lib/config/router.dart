import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/providers/auth_provider.dart';
import '../features/map/screens/map_screen.dart';
import '../features/navigation/screens/navigation_screen.dart';
import '../features/admin/screens/admin_login_screen.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';

/// App router configuration using go_router.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // ── User-facing routes ──────────────────────────────────────────────
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const MapScreen(),
    ),
    GoRoute(
      path: '/navigate/:locationId',
      name: 'navigate',
      builder: (context, state) {
        final locationId = state.pathParameters['locationId'] ?? '';
        return NavigationScreen(locationId: locationId);
      },
    ),

    // ── Admin routes ────────────────────────────────────────────────────
    GoRoute(
      path: '/admin/login',
      name: 'adminLogin',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      name: 'adminDashboard',
      builder: (context, state) => const AdminDashboardScreen(),
      redirect: (context, state) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        if (!auth.isLoggedIn) return '/admin/login';
        return null;
      },
    ),
  ],
);
