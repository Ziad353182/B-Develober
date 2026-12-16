import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';

/// Builds the application's navigation graph.
///
/// Declarative routing is used so that deep links from push notifications
/// resolve to the same destinations as in app navigation.
abstract final class AppRouter {
  static GoRouter create() => GoRouter(
    initialLocation: AppRoutes.splashPath,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splashPath,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.notificationsPath,
        name: AppRoutes.notificationsName,
        builder: (context, state) =>
            NotificationsPage(onOpenRoute: (route) => context.push(route)),
      ),
    ],
    errorBuilder: (context, state) => _RouteErrorPage(location: state.uri.path),
  );
}

/// Shown when a deep link points at a route that does not exist.
class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text('Route not found: $location')));
}
