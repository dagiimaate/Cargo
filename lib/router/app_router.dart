import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/shipment_provider.dart';

import '../screens/auth_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/home_screen.dart';
import '../screens/add_shipment_screen.dart';
import '../screens/shipment_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/admin_shipment_screen.dart';

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;

      final authPage = path == '/login' || path == '/register';

      if (!auth.isLoggedIn) {
        return authPage ? null : '/login';
      }

      if (authPage) {
        return auth.isAdmin ? '/admin' : '/';
      }

      if (path.startsWith('/admin') && !auth.isAdmin) {
        return '/';
      }

      if (auth.isAdmin && !path.startsWith('/admin') && path != '/profile') {
        return '/admin';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, state) => const AuthScreen()),
      GoRoute(
        path: '/register',
        builder: (_, state) => const AuthScreen(register: true),
      ),

      GoRoute(path: '/', builder: (_, state) => const HomeScreen()),
      GoRoute(path: '/admin', builder: (_, state) => const AdminScreen()),
      GoRoute(path: '/profile', builder: (_, state) => const ProfileScreen()),

      GoRoute(
        path: '/admin/shipment/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;

          return AdminShipmentScreen(id: id);
        },
      ),
      GoRoute(
        path: '/add-shipment',
        builder: (_, state) => const AddShipmentScreen(),
      ),
      GoRoute(
        path: '/shipment/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ShipmentDetailScreen(id: id);
        },
      ),
      GoRoute(
        path: '/edit-shipment/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;

          final item = context.read<ShipmentProvider>().getById(id);

          if (item == null || !item.canEdit) {
            return Scaffold(
              appBar: AppBar(title: const Text('Ачаа засах')),
              body: const Center(child: Text('Ачаа засах боломжгүй')),
            );
          }

          return AddShipmentScreen(shipment: item);
        },
      ),
    ],
  );
}
