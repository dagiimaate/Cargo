import 'package:cargo/screens/admin_screen.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth_screen.dart';
// ignore: duplicate_import
import '../screens/admin_screen.dart';
import '../screens/home_screen.dart';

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

      if (path == '/admin' && !auth.isAdmin) {
        return '/';
      }

      if (path == '/' && auth.isAdmin) {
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
    ],
  );
}
