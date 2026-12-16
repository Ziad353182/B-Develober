import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/logging/app_logger.dart';
import '../../core/presentation/widgets/widgets.dart';
import '../../core/theme/tokens/tokens.dart';
import '../../features/auth/domain/entities/auth_session.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/password_recovery_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/login_success_page.dart';
import '../../features/auth/presentation/pages/password_recovery_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/patient_request/presentation/pages/chosen_order_page.dart';
import '../../features/patient_request/presentation/pages/patient_request_details_page.dart';
import '../../features/patient_request/presentation/pages/patient_request_list_page.dart';
import '../../features/registration/domain/entities/registration_outcome.dart';
import '../../features/registration/presentation/cubit/registration_cubit.dart';
import '../../features/registration/presentation/pages/pharmacy_registration_page.dart';
import '../../features/registration/presentation/pages/registration_rejected_page.dart';
import '../../features/registration/presentation/pages/registration_under_review_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/warehouse/presentation/pages/credit_request_page.dart';
import '../../features/warehouse/presentation/pages/warehouse_details_page.dart';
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
          path: '/requests/:requestId/chosen-order',
          name: AppRoutes.chosenOrderName,
          builder: (context, state) {
            final requestId = state.pathParameters['requestId']!;
            void backToDetails() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.requestDetailsPath(requestId));
              }
            }

            return PopScope(
              // A cold deep link has nothing underneath, so system back
              // would otherwise close the app. Route it to the details
              // page this order was chosen from.
              canPop: context.canPop(),
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  backToDetails();
                }
              },
              child: ChosenOrderPage(
                requestId: requestId,
                onBack: backToDetails,
                onViewPrescription: () =>
                    context.push(AppRoutes.requestDetailsPath(requestId)),
              ),
            );
          },
        ),
        GoRoute(
          path: '/requests/:requestId',
          name: AppRoutes.requestDetailsName,
          builder: (context, state) {
            final requestId = state.pathParameters['requestId']!;
            void backToList() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.requestsPath);
              }
            }

            return PopScope(
              // A cold deep link has nothing underneath, so system back
              // would otherwise close the app. Route it to the request
              // list instead of assuming a stack.
              canPop: context.canPop(),
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  backToList();
                }
              },
              child: PatientRequestDetailsPage(
                requestId: requestId,
                onBack: backToList,
                onOpenChosenOrder: (id) =>
                    context.push(AppRoutes.chosenOrderPath(id)),
              ),
            );
          },
        ),
        GoRoute(
          path: '/warehouses/:warehouseId/credit-request',
          name: AppRoutes.creditRequestName,
          builder: (context, state) {
            final warehouseId = state.pathParameters['warehouseId']!;
            void backToPayment() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.warehouseDetailsPath(warehouseId));
              }
            }

            return PopScope(
              // A cold deep link has nothing underneath, so system back would
              // otherwise close the app. Route it through the form's own back,
              // which lands on the warehouse.
              canPop: context.canPop(),
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  backToPayment();
                }
              },
              child: CreditRequestPage(
                warehouseId: warehouseId,
                // A cold deep link has nothing underneath to pop to, so back
                // lands on the warehouse instead of assuming a stack.
                onBackToPayment: backToPayment,
              ),
            );
          },
        ),
        GoRoute(
          path: '/warehouses/:warehouseId',
          name: AppRoutes.warehouseDetailsName,
          builder: (context, state) {
            final warehouseId = state.pathParameters['warehouseId']!;
            void backToHome() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.homePath);
              }
            }

            return PopScope(
              // Until the warehouse entry decision lands, a cold deep link
              // to this page has nothing under it: the button shows as
              // designed and back lands on home instead of hiding.
              canPop: context.canPop(),
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  backToHome();
                }
              },
              child: WarehouseDetailsPage(
                warehouseId: warehouseId,
                onBackToHome: backToHome,
                onRequestCredit: () async {
                  await context.push(AppRoutes.creditRequestPath(warehouseId));
                },
              ),
            );
          },
        ),
        // The shell owns the bottom navigation bar: list screens are its
        // branches and show it; a detail route declared outside the shell
        // opens over the stack without it.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            final selected =
                AppBottomNavDestination.values[navigationShell.currentIndex];

            return AppScaffold(
              bottomBarFullBleed: true,
              bottomBar: AppBottomNavigationBar(
                selectedDestination: selected,
                onDestinationSelected: (destination) =>
                    navigationShell.goBranch(
                      destination.index,
                      initialLocation:
                          destination.index == navigationShell.currentIndex,
                    ),
                // Badge counts arrive with the state that owns them; until
                // then both stay null and no badge is drawn.
              ),
              body: navigationShell,
            );
          },
          branches: <StatefulShellBranch>[
            for (final destination in AppBottomNavDestination.values)
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: _pathOf(destination),
                    name: _nameOfDestination(destination),
                    builder: (context, state) =>
                        destination ==
                            AppBottomNavDestination.prescriptionRequest
                        ? PatientRequestListPage(
                            onReviewRequest: (requestId) => context.push(
                              AppRoutes.requestDetailsPath(requestId),
                            ),
                          )
                        : _ShellPlaceholderPage(destination: destination),
                  ),
                ],
              ),
          ],
        ),
        GoRoute(
          path: AppRoutes.notificationsPath,
          name: AppRoutes.notificationsName,
          builder: (context, state) =>
              NotificationsPage(onOpenRoute: (route) => context.push(route)),
        ),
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
                  onSignedIn: (session) => _goToAccount(context, session),
                  onRegisterRequested: () =>
                      context.goNamed(AppRoutes.registrationName),
                  onForgotPasswordRequested: () =>
                      context.goNamed(AppRoutes.passwordRecoveryName),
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
        // Recovery gets its own cubit, outside the sign-in shell: it is a
        // separate request with its own in-flight state, and leaving it
        // inside would keep a half-typed recovery alive behind the sign-in
        // form for as long as the shell lives.
        GoRoute(
          path: AppRoutes.passwordRecoveryPath,
          name: AppRoutes.passwordRecoveryName,
          pageBuilder: (context, state) => _fadeThrough(
            state,
            BlocProvider<PasswordRecoveryCubit>(
              create: (_) => serviceLocator<PasswordRecoveryCubit>(),
              child: PasswordRecoveryPage(
                onBackToSignIn: () => context.goNamed(AppRoutes.loginName),
              ),
            ),
          ),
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
                  onSignInRequested: () => context.goNamed(AppRoutes.loginName),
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

  static String _pathOf(AppBottomNavDestination destination) =>
      switch (destination) {
        AppBottomNavDestination.home => AppRoutes.homePath,
        AppBottomNavDestination.cart => AppRoutes.cartPath,
        AppBottomNavDestination.prescriptionRequest => AppRoutes.requestsPath,
        AppBottomNavDestination.account => AppRoutes.accountPath,
      };

  static String _nameOfDestination(AppBottomNavDestination destination) =>
      switch (destination) {
        AppBottomNavDestination.home => AppRoutes.homeName,
        AppBottomNavDestination.cart => AppRoutes.cartName,
        AppBottomNavDestination.prescriptionRequest => AppRoutes.requestsName,
        AppBottomNavDestination.account => AppRoutes.accountName,
      };

  /// Sends a signed-in pharmacist on.
  ///
  /// There is nothing to branch on. A successful sign-in means the backend
  /// issued tokens, and section 3.1.7 of the API contract refuses every other
  /// case with a 401 — including an account that exists but is not yet
  /// active. So the "awaiting approval" and "not approved" screens, which an
  /// earlier version of this method routed to, are unreachable from sign-in;
  /// they belong to registration, which does return an `approvalStatus`.
  ///
  /// `go` rather than `push`, because there is nothing behind a result to go
  /// back to. The destination is the placeholder success screen until the
  /// home screen exists.
  static void _goToAccount(BuildContext context, AuthSession session) {
    context.goNamed(AppRoutes.loginSuccessName);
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

/// Stands in a shell branch until its feature screen exists.
///
/// The branch and its path are real, so navigation, deep links and the bar's
/// selected state can be exercised now; the page itself carries no behaviour
/// a feature would have to undo.
class _ShellPlaceholderPage extends StatelessWidget {
  const _ShellPlaceholderPage({required this.destination});

  final AppBottomNavDestination destination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (destination) {
      AppBottomNavDestination.home => l10n.navHome,
      AppBottomNavDestination.cart => l10n.navCart,
      AppBottomNavDestination.prescriptionRequest =>
        l10n.navPrescriptionRequest,
      AppBottomNavDestination.account => l10n.navAccount,
    };

    return Center(child: Text(label, style: AppTypography.pageTitle));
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
