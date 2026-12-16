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

  void emit(bool value) {
    connected = value;
    _controller.add(value);
  }

  @override
  Future<bool> get isConnected async => connected;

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
}
