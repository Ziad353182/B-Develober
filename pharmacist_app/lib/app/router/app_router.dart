import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/logging/app_logger.dart';
import '../../core/presentation/widgets/widgets.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../core/theme/tokens/tokens.dart';
import '../../features/auth/domain/entities/login_outcome.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/login_success_page.dart';
import '../../features/registration/domain/entities/registration_outcome.dart';
import '../../features/registration/presentation/cubit/registration_cubit.dart';
import '../../features/registration/presentation/pages/pharmacy_registration_page.dart';
import '../../features/registration/presentation/pages/registration_rejected_page.dart';
import '../../features/registration/presentation/pages/registration_under_review_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../di/service_locator.dart';
import 'app_routes.dart';

/// Reports whether there is a signed-in session, and notifies on a change.
///
/// Implemented by the authentication feature. The router depends on this
/// interface rather than on the feature, so the redirect below can be written
/// and tested before the feature exists — and so the feature does not have to
/// reach into the router to force a rebuild.
abstract interface class AuthenticationStatus implements Listenable {
  /// Whether a session is currently valid, as far as the app knows.
  bool get isAuthenticated;

  /// Whether the status has been read from storage yet. The redirect must not
  /// send anyone to a sign-in screen while this is false, or a cold start on a
  /// signed-in device flashes the login page.
  bool get isResolved;
}

/// The status used until the authentication feature supplies one.
///
/// Reports resolved and unauthenticated, which makes the redirect a no-op: with
/// no sign-in screen to send anyone to, redirecting would be a loop.
class UnknownAuthenticationStatus extends ChangeNotifier
    implements AuthenticationStatus {
  @override
  bool get isAuthenticated => false;

  @override
  bool get isResolved => true;
}

/// Builds the application's navigation graph.
///
/// Declarative routing is used so that deep links from push notifications
/// resolve to the same destinations as in-app navigation.
///
/// The authentication redirect and `refreshListenable` are wired here so the
/// feature only has to supply an [AuthenticationStatus]: when the session ends
/// mid-session — a 401 the refresh could not recover — the status notifies, the
/// router re-evaluates, and every open screen leaves for the sign-in page
/// without any of them knowing about authentication.
abstract final class AppRouter {
  static GoRouter create({
    required AppLogger logger,
    AuthenticationStatus? authenticationStatus,
  }) {
    final status = authenticationStatus ?? UnknownAuthenticationStatus();

    return GoRouter(
      // Sign-in is where the application starts: a returning pharmacist
      // signs in, and a new one reaches the form through the link on it.
      // There is still no session to resolve and no home to send anyone to,
      // so the redirect below stays a no-op.
      initialLocation: AppRoutes.loginPath,
      refreshListenable: status,
      observers: <NavigatorObserver>[AppRouteObserver(logger)],
      redirect: (context, state) => _redirect(status, state),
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
        // One cubit for the whole sign-in flow. A shell rather than a plain
        // route for the same reason the registration flow has one: the
        // pharmacist can be sent from this form to a result screen and back,
        // and must not find the form they filled in emptied.
        ShellRoute(
          builder: (context, state, child) => BlocProvider<LoginCubit>(
            create: (_) => serviceLocator<LoginCubit>(),
            child: child,
          ),
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.loginPath,
              name: AppRoutes.loginName,
              pageBuilder: (context, state) => _fadeThrough(
                state,
                LoginPage(
                  onSignedIn: (outcome) => _goToAccount(context, outcome),
                  onRegisterRequested: () =>
                      context.goNamed(AppRoutes.registrationName),
                  // The approved design has no password-recovery screen, so
                  // there is nothing to open. The router says so rather than
                  // the form knowing anything about it.
                  onForgotPasswordRequested: () => AppSnackBar.info(
                    context,
                    context.l10n.demoForgotPasswordPending,
                  ),
                ),
              ),
            ),
            GoRoute(
              path: AppRoutes.loginSuccessPath,
              name: AppRoutes.loginSuccessName,
              pageBuilder: (context, state) =>
                  _fadeThrough(state, const LoginSuccessPage()),
            ),
          ],
        ),
        // One cubit for the whole registration flow, not one per screen.
        //
        // The rejected screen's only action is "edit the details", and a
        // pharmacist who is told to correct one field must not find the
        // other six empty. The form's values therefore have to outlive the
        // move to a result screen and back, which a cubit created per route
        // cannot do. The backend would otherwise be the place to re-read a
        // submitted registration from, and there is no such endpoint.
        ShellRoute(
          builder: (context, state, child) => BlocProvider<RegistrationCubit>(
            create: (_) => serviceLocator<RegistrationCubit>(),
            child: child,
          ),
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.registrationPath,
              name: AppRoutes.registrationName,
              pageBuilder: (context, state) => _fadeThrough(
                state,
                PharmacyRegistrationPage(
                  onSubmitted: (outcome) => _goToResult(context, outcome),
                  onSignInRequested: () =>
                      context.goNamed(AppRoutes.loginName),
                ),
              ),
            ),
            GoRoute(
              path: AppRoutes.registrationUnderReviewPath,
              name: AppRoutes.registrationUnderReviewName,
              pageBuilder: (context, state) =>
                  _fadeThrough(state, const RegistrationUnderReviewPage()),
            ),
            GoRoute(
              path: AppRoutes.registrationRejectedPath,
              name: AppRoutes.registrationRejectedName,
              pageBuilder: (context, state) => _fadeThrough(
                state,
                RegistrationRejectedPage(
                  // The reviewer's note travels with the navigation rather
                  // than being refetched: it came back with the submission,
                  // and the screen is the only thing that needs it.
                  administrationNote: state.extra as String?,
                  onEditDetails: () =>
                      context.goNamed(AppRoutes.registrationName),
                ),
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) {
        // The path is a diagnostic, not something to put on screen: a deep
        // link can carry an order or a patient identifier. Logged without its
        // query string, shown to the user as a sentence.
        logger.warning('No route for ${state.uri.path}');
        return const _RouteErrorPage();
      },
    );
  }

  /// Sends a recognised account to the screen its status belongs on.
  ///
  /// An account still waiting, or sent back with notes, lands on the screens
  /// the registration flow already has: it is the same condition, and a
  /// second pair of screens saying the same thing is two places to keep in
  /// step. `go` rather than `push`, because there is nothing behind a result
  /// to go back to.
  static void _goToAccount(BuildContext context, LoginOutcome outcome) {
    switch (outcome.status) {
      case PharmacistAccountStatus.active:
        context.goNamed(AppRoutes.loginSuccessName);
      case PharmacistAccountStatus.pendingApproval:
        context.goNamed(AppRoutes.registrationUnderReviewName);
      case PharmacistAccountStatus.notApproved:
        context.goNamed(
          AppRoutes.registrationRejectedName,
          extra: outcome.administrationNote,
        );
    }
  }

  /// Sends a completed submission to the screen its outcome belongs on.
  ///
  /// `go` rather than `push`: the form has been sent, so there is nothing
  /// behind the result to go back to, which is also why neither result
  /// screen draws a back button.
  static void _goToResult(BuildContext context, RegistrationOutcome outcome) {
    switch (outcome.status) {
      case RegistrationStatus.underReview:
        context.goNamed(AppRoutes.registrationUnderReviewName);
      case RegistrationStatus.rejected:
        context.goNamed(
          AppRoutes.registrationRejectedName,
          extra: outcome.administrationNote,
        );
    }
  }

  /// The transition between the form and its result.
  ///
  /// A cross fade, not a slide: the two screens are the same step of the
  /// same task seen a moment apart, and a push animation would say the
  /// pharmacist had gone somewhere else. The design specifies no transition,
  /// so this is the quietest one that still reads as a change.
  static CustomTransitionPage<void> _fadeThrough(
    GoRouterState state,
    Widget child,
  ) => CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: AppDurations.medium,
    reverseTransitionDuration: AppDurations.medium,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
  );

  /// The authentication gate.
  ///
  /// Deliberately minimal while there are no feature routes: it has nowhere to
  /// send anyone. The shape is here — and the paths each feature must declare
  /// are named in the comments — so adding the sign-in screen is filling in two
  /// constants rather than redesigning the router.
  static String? _redirect(AuthenticationStatus status, GoRouterState state) {
    // Nothing is decided until the session has been read from secure storage.
    if (!status.isResolved) {
      return null;
    }

    // Once the auth feature declares `AppRoutes.loginPath` and the first
    // protected route, this becomes:
    //
    //   final isOnLogin = state.matchedLocation == AppRoutes.loginPath;
    //   if (!status.isAuthenticated && !isOnLogin) return AppRoutes.loginPath;
    //   if (status.isAuthenticated && isOnLogin) return AppRoutes.homePath;
    //
    // It is not written now because both constants would be invented, and a
    // guessed path is one the deep links and push payloads have to match later.
    return null;
  }
}

/// Logs navigation through the application logger.
///
/// Route names only — never a path's query string or an extra, because a deep
/// link from a notification can carry an order or a patient identifier, and the
/// device log is not where those belong.
class AppRouteObserver extends NavigatorObserver {
  AppRouteObserver(this._logger);

  final AppLogger _logger;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logger.debug('Navigated to ${_nameOf(route)}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logger.debug('Returned to ${_nameOf(previousRoute)}');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _logger.debug('Replaced with ${_nameOf(newRoute)}');
  }

  /// The route's declared name, falling back to its path. Never its arguments.
  String _nameOf(Route<dynamic>? route) {
    final settings = route?.settings;
    if (settings == null) {
      return 'unknown';
    }
    return settings.name ?? 'unnamed';
  }
}

/// Shown when a deep link points at a route that does not exist.
///
/// Carries no action: with no feature routes declared yet there is nowhere to
/// send anyone, and a button that does nothing is worse than none.
class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: context.appColors.surfaceApp,
      body: SafeArea(
        child: AppMessageState.error(
          title: l10n.routeNotFoundTitle,
          message: l10n.routeNotFoundMessage,
        ),
      ),
    );
  }
}
