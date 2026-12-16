import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  testWidgets('renders the label above the box', (tester) async {
    await tester.pumpWidget(
      testHarness(const AppTextField(label: 'رقم الترخيص')),
    );

    expect(find.text('رقم الترخيص'), findsOneWidget);

    final labelY = tester.getTopLeft(find.text('رقم الترخيص')).dy;
    final fieldY = tester.getTopLeft(find.byType(TextFormField)).dy;

    // The design puts the label above the field rather than floating it inside.
    expect(labelY, lessThan(fieldY));
  });

  testWidgets('reports typing through onChanged', (tester) async {
    final typed = <String>[];

    await tester.pumpWidget(
      testHarness(AppTextField(label: 'Licence', onChanged: typed.add)),
    );

    await tester.enterText(find.byType(TextFormField), 'ABC123');

    expect(typed, <String>['ABC123']);
  });

  testWidgets('shows an external error message', (tester) async {
    // A ValidationFailure naming this field: the backend's verdict outranks
    // the client's guess.
    await tester.pumpWidget(
      testHarness(
        const AppTextField(label: 'Licence', errorText: 'رقم غير صحيح'),
      ),
    );

    expect(find.text('رقم غير صحيح'), findsOneWidget);
  });

  testWidgets('shows helper text when there is no error', (tester) async {
    await tester.pumpWidget(
      testHarness(
        const AppTextField(label: 'Licence', helperText: 'Ten digits'),
      ),
    );

    expect(find.text('Ten digits'), findsOneWidget);
  });

  testWidgets('marks a required field', (tester) async {
    await tester.pumpWidget(
      testHarness(const AppTextField(label: 'Licence', isRequired: true)),
    );

    final label = tester.widget<Text>(
      find.descendant(
        of: find.byType(AppTextField),
        matching: find.byType(Text),
      ),
    );

    expect(label.textSpan?.toPlainText(), 'Licence *');
  });

  testWidgets('inherits RTL in Arabic', (tester) async {
    await tester.pumpWidget(testHarness(const AppTextField(label: 'الاسم')));

    // The field passes no direction of its own, so it inherits the ambient one
    // — and keeps following it after an in-app language switch.
    final editor = tester.widget<EditableText>(find.byType(EditableText));

    expect(editor.textDirection, isNull);
    expect(
      Directionality.of(tester.element(find.byType(EditableText))),
      TextDirection.rtl,
    );
  });

  testWidgets('forceLtr overrides the ambient direction', (tester) async {
    // For a phone number or a licence code, which are read left to right in
    // Arabic too.
    await tester.pumpWidget(
      testHarness(const AppTextField(label: 'رقم الهاتف', forceLtr: true)),
    );

    final editor = tester.widget<EditableText>(find.byType(EditableText));

    expect(editor.textDirection, TextDirection.ltr);
  });

  testWidgets('a disabled field does not accept input', (tester) async {
    final typed = <String>[];

    await tester.pumpWidget(
      testHarness(
        AppTextField(label: 'Licence', enabled: false, onChanged: typed.add),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'x');

    expect(typed, isEmpty);
  });

  group('AppPasswordField', () {
    testWidgets('starts obscured and reveals on the toggle', (tester) async {
      await tester.pumpWidget(
        testHarness(const AppPasswordField(label: 'كلمة المرور')),
      );

      expect(findAppIcon(AppIcons.passwordShow), findsOneWidget);
      expect(findAppIcon(AppIcons.passwordHide), findsNothing);

      await tester.tap(findAppIcon(AppIcons.passwordShow));
      await tester.pumpAndSettle();

      expect(findAppIcon(AppIcons.passwordHide), findsOneWidget);
    });

    testWidgets('the toggle carries a translated tooltip', (tester) async {
      final l10n = await loadLocalizations(AppLocalizationConfig.arabic);

      await tester.pumpWidget(
        testHarness(const AppPasswordField(label: 'كلمة المرور')),
      );

      expect(find.byTooltip(l10n.actionShowPassword), findsOneWidget);
    });
  });
}
