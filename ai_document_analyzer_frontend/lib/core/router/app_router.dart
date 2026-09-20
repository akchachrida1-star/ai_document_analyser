import 'package:ai_document_analyzer/core/presentation/admin_shell.dart';
import 'package:ai_document_analyzer/core/presentation/app_shell.dart';
import 'package:ai_document_analyzer/features/auth/presentation/screens/edit_profile_page.dart';
import 'package:ai_document_analyzer/features/auth/presentation/screens/login_page.dart';
import 'package:ai_document_analyzer/features/auth/presentation/screens/profile_page.dart';
import 'package:ai_document_analyzer/features/auth/presentation/screens/register_page.dart';
import 'package:ai_document_analyzer/features/auth/provider/auth_provider.dart';
import 'package:ai_document_analyzer/features/documents/presentation/screens/list_page.dart';
import 'package:ai_document_analyzer/features/documents/presentation/screens/results_page.dart';
import 'package:ai_document_analyzer/features/documents/presentation/screens/upload_page.dart';
import 'package:ai_document_analyzer/features/home/presentation/pages/home_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


/// Bridges Riverpod state changes to go_router's `refreshListenable`.
/// Every time [authControllerProvider] emits, this notifies go_router so it
/// re-runs `redirect` — e.g. the moment login succeeds, the router kicks the
/// user off `/login` without needing a manual `context.goNamed(...)` call.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(this._ref) {
    _ref.listen<AuthState>(authControllerProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

final _authRefreshProvider = Provider<_AuthRefreshNotifier>((ref) {
  final notifier = _AuthRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Public entry point: watch this in `main.dart` and pass it to
/// `MaterialApp.router(routerConfig: ref.watch(appRouterProvider))`.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(_authRefreshProvider);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      print('redirect fired: location=${state.matchedLocation}, status=${authState.status}, isAdmin=${authState.user?.isAdmin}, user=${authState.user}');

      final authStatus = authState.status;
      final user = authState.user;

      final isLoggingIn = state.matchedLocation == '/login';
      final isRegistering = state.matchedLocation == '/register';

      final isAdminRoute = state.matchedLocation.startsWith('/admin');

      if (authStatus == AuthStatus.unknown) return null;

      final isAuthenticated = authStatus == AuthStatus.authenticated;

      if (!isAuthenticated && !isLoggingIn && !isRegistering) return '/login';

      if (isAuthenticated && (isLoggingIn || isRegistering)) {
        return (user?.isAdmin ?? false) ? '/admin' : '/home';
      }

      if (isAdminRoute && (user == null || !user.isAdmin)) return '/home';

      return null;
    },
    routes: [
      GoRoute(
        name: 'admin',
        path: '/admin',
        builder: (context, state) => const AdminShell(),
      ),
      GoRoute(
        name: 'login',
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        name: 'register',
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      GoRoute(
        name: 'home',
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),

      // Every route nested here is protected by the redirect above and
      // shares the AppShell (NavigationRail) without rebuilding it.
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [

          GoRoute(
            name: 'upload',
            path: '/upload',
            // Passing onViewDocument here is what makes the upload page's
            // auto-navigate-on-success logic actually fire. Without this,
            // widget.onViewDocument is null and nothing happens after upload.
            builder: (context, state) => UploadPage(
              onViewDocument: (id) => context.goNamed(
                'results',
                pathParameters: {'documentId': '$id'},
              ),
            ),
          ),
          GoRoute(
            name: 'documents',
            path: '/documents',
            builder: (context, state) => const DocumentsListPage(),
          ),
          GoRoute(
            name: 'results',
            path: '/results/:documentId',
            builder: (context, state) {
              final documentId = int.parse(state.pathParameters['documentId']!);
              return ResultsPage(documentId: documentId);
            },
          ),
          GoRoute(
            name: 'settings',
            path: '/settings',
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            name: 'editProfile',
            path: '/editProfile',
            builder: (context, state) => const EditProfilePage(),
          ),
        ],
      ),
    ],
  );
});

/// Temporary stand-in so the rail's Documents/Settings destinations have
/// somewhere to go. Swap for real pages as you build them.
class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('$title — coming soon'));
  }
}