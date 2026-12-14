import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/network/token_refresh_coordinator.dart';

/// Counts how many times it was asked to refresh, and can be held open so a
/// test can start several callers while one refresh is in flight.
class _CountingRefresher implements TokenRefresher {
  _CountingRefresher(this._outcome, {this._gate});

  final TokenRefreshOutcome _outcome;
  final Completer<void>? _gate;

  int calls = 0;

  @override
  Future<TokenRefreshOutcome> refresh() async {
    calls++;
    if (_gate != null) {
      await _gate.future;
    }
    return _outcome;
  }
}

class _ThrowingRefresher implements TokenRefresher {
  int calls = 0;

  @override
  Future<TokenRefreshOutcome> refresh() async {
    calls++;
    throw StateError('refresh endpoint is down');
  }
}

void main() {
  const logger = ConsoleAppLogger(isVerbose: false);

  test('three concurrent callers trigger exactly ONE refresh', () async {
    // The bug this prevents: a screen fires three requests, the token has just
    // expired, all three come back 401. Without the coordinator each one starts
    // its own refresh, the second and third present a refresh token the first
    // has already consumed, and the pharmacist is signed out mid-task.
    final gate = Completer<void>();
    final refresher = _CountingRefresher(
      TokenRefreshOutcome.renewed,
      gate: gate,
    );
    final coordinator = TokenRefreshCoordinator(refresher, logger);

    final futures = <Future<TokenRefreshOutcome>>[
      coordinator.refresh(),
      coordinator.refresh(),
      coordinator.refresh(),
    ];

    expect(coordinator.isRefreshing, isTrue);

    gate.complete();
    final outcomes = await Future.wait(futures);

    expect(refresher.calls, 1);
    expect(outcomes, everyElement(TokenRefreshOutcome.renewed));
  });

  test('every caller receives the same outcome, including a failure', () async {
    final gate = Completer<void>();
    final refresher = _CountingRefresher(
      TokenRefreshOutcome.sessionExpired,
      gate: gate,
    );
    final coordinator = TokenRefreshCoordinator(refresher, logger);

    final futures = <Future<TokenRefreshOutcome>>[
      coordinator.refresh(),
      coordinator.refresh(),
    ];
    gate.complete();

    expect(
      await Future.wait(futures),
      everyElement(TokenRefreshOutcome.sessionExpired),
    );
    expect(refresher.calls, 1);
  });

  test('a later refresh starts a new attempt', () async {
    // The de-duplication must not become a cache: once a refresh has finished,
    // the next 401 is a new situation.
    final refresher = _CountingRefresher(TokenRefreshOutcome.renewed);
    final coordinator = TokenRefreshCoordinator(refresher, logger);

    await coordinator.refresh();
    await coordinator.refresh();

    expect(refresher.calls, 2);
  });

  test('a thrown refresh reports failed, not sessionExpired', () async {
    // A refresh that threw may mean the network is down, not that the session
    // was revoked — signing the user out on that basis would be a guess.
    final refresher = _ThrowingRefresher();
    final coordinator = TokenRefreshCoordinator(refresher, logger);

    expect(await coordinator.refresh(), TokenRefreshOutcome.failed);
  });

  test('a thrown refresh does not wedge later callers', () async {
    // The in-flight future is cleared in a `finally`; without that, every
    // later caller awaits a future that never completes again.
    final refresher = _ThrowingRefresher();
    final coordinator = TokenRefreshCoordinator(refresher, logger);

    await coordinator.refresh();
    await coordinator.refresh();

    expect(refresher.calls, 2);
    expect(coordinator.isRefreshing, isFalse);
  });

  test('the placeholder refresher reports failed, never expired', () async {
    // With nothing wired up the app cannot renew; that is not the same as the
    // user's session having been revoked.
    expect(
      await const UnavailableTokenRefresher().refresh(),
      TokenRefreshOutcome.failed,
    );
  });
}
