import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/network/network_status.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

/// A connectivity source the test drives by hand: [emit] is the radio
/// dropping or coming back, without any platform channel.
final class _FakeNetworkStatus implements NetworkStatus {
  _FakeNetworkStatus({required this.connected});

  final StreamController<bool> _controller = StreamController<bool>.broadcast(
    sync: true,
  );
  bool connected;
  Completer<bool>? initialGate;

  void emit(bool value) {
    connected = value;
    _controller.add(value);
  }

  @override
  Future<bool> get isConnected {
    final gate = initialGate;
    if (gate != null) {
      return gate.future;
    }
    return Future<bool>.value(connected);
  }

  @override
  Stream<bool> get onStatusChange => _controller.stream;

  @override
  Future<void> dispose() => _controller.close();
}

void main() {
  Future<void> pumpListener(
    WidgetTester tester,
    _FakeNetworkStatus fake,
  ) async {
    await tester.pumpWidget(
      testHarness(
        OfflineToastListener(networkStatus: fake, child: const Text('page')),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the toast shows when the connection drops and clears on recovery',
    (tester) async {
      final fake = _FakeNetworkStatus(connected: true);
      addTearDown(fake.dispose);
      await pumpListener(tester, fake);

      expect(find.text('أنت غير متصل بالإنترنت'), findsNothing);

      fake.emit(false);
      await tester.pumpAndSettle();

      expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);
      expect(findAppIcon(AppIcons.offline), findsOneWidget);

      // A repeated offline event must not stack a second toast.
      fake.emit(false);
      await tester.pumpAndSettle();
      expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);

      fake.emit(true);
      await tester.pumpAndSettle();
      expect(find.text('أنت غير متصل بالإنترنت'), findsNothing);

      fake.emit(false);
      await tester.pumpAndSettle();
      expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);

      fake.emit(true);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('starting offline shows the toast without any change event', (
    tester,
  ) async {
    final fake = _FakeNetworkStatus(connected: false);
    addTearDown(fake.dispose);
    await pumpListener(tester, fake);

    expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);

    fake.emit(true);
    await tester.pumpAndSettle();
    expect(find.text('أنت غير متصل بالإنترنت'), findsNothing);
  });

  testWidgets('a late initial answer does not override a newer online event', (
    tester,
  ) async {
    final fake = _FakeNetworkStatus(connected: false)
      ..initialGate = Completer<bool>();
    addTearDown(fake.dispose);

    await tester.pumpWidget(
      testHarness(
        OfflineToastListener(networkStatus: fake, child: const Text('page')),
      ),
    );
    await tester.pump();
    fake.emit(true);
    await tester.pump();
    fake.initialGate!.complete(false);
    await tester.pumpAndSettle();

    expect(find.text('أنت غير متصل بالإنترنت'), findsNothing);
  });

  testWidgets('recovery leaves an unrelated snack bar on screen', (
    tester,
  ) async {
    final fake = _FakeNetworkStatus(connected: true);
    addTearDown(fake.dispose);
    late BuildContext pageContext;

    await tester.pumpWidget(
      testHarness(
        OfflineToastListener(
          networkStatus: fake,
          child: Builder(
            builder: (context) {
              pageContext = context;
              return const Text('page');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    fake.emit(false);
    await tester.pumpAndSettle();
    expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);

    AppSnackBar.info(pageContext, 'رسالة أخرى');
    await tester.pumpAndSettle();
    expect(find.text('رسالة أخرى'), findsOneWidget);

    fake.emit(true);
    await tester.pumpAndSettle();
    expect(find.text('رسالة أخرى'), findsOneWidget);
    expect(find.text('أنت غير متصل بالإنترنت'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a new network source replaces the old subscription', (
    tester,
  ) async {
    final first = _FakeNetworkStatus(connected: true);
    final second = _FakeNetworkStatus(connected: true);
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await tester.pumpWidget(
      testHarness(
        OfflineToastListener(networkStatus: first, child: const Text('page')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      testHarness(
        OfflineToastListener(networkStatus: second, child: const Text('page')),
      ),
    );
    await tester.pumpAndSettle();

    second.emit(false);
    await tester.pumpAndSettle();
    expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);

    first.emit(true);
    await tester.pumpAndSettle();
    expect(find.text('أنت غير متصل بالإنترنت'), findsOneWidget);

    second.emit(true);
    await tester.pumpAndSettle();
    expect(find.text('أنت غير متصل بالإنترنت'), findsNothing);
  });
}
