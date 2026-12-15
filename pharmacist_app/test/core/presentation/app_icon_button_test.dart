import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, int? badgeCount) async {
    await tester.pumpWidget(
      testHarness(
        AppIconButton(
          icon: AppIcons.chat,
          tooltip: 'المحادثة',
          badgeCount: badgeCount,
          onPressed: () {},
        ),
      ),
    );
  }

  testWidgets('a zero badge stays hidden', (tester) async {
    await pumpButton(tester, 0);

    expect(find.text('0'), findsNothing);
  });

  testWidgets('a negative badge stays hidden', (tester) async {
    await pumpButton(tester, -1);

    expect(find.text('-1'), findsNothing);
  });

  testWidgets('a positive badge shows its count', (tester) async {
    await pumpButton(tester, 5);

    expect(find.text('5'), findsOneWidget);
  });
}
