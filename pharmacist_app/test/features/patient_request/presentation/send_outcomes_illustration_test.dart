import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/patient_request/data/mock_patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/patient_request_module.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/patient_request_details_page.dart';

import '../../../support/test_harness.dart';

/// A repository whose first offer send fails.
final class _FailFirstSendRepository implements PatientRequestRepository {
  _FailFirstSendRepository(this._delegate);

  final PatientRequestRepository _delegate;
  int _sendAttempts = 0;

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      _delegate.fetchRequests(status: status);

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      _delegate.fetchRequestDetails(requestId);

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) async {
    _sendAttempts += 1;
    if (_sendAttempts == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'send failed once'),
      );
    }
    return _delegate.sendOffer(offer);
  }

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) =>
      _delegate.fetchChosenOrder(requestId);

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => _delegate.advanceOrderStatus(requestId, nextStatus);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) =>
      _delegate.fetchChatMessages(requestId);

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      _delegate.sendChatMessage(requestId, body);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadAppFonts);

  const surface = Size(375, 812);

  Future<void> setSurface(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = surface;
    addTearDown(tester.view.reset);
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    final target = finder.first;
    for (var attempt = 0; attempt < 40; attempt++) {
      await tester.pumpAndSettle();
      if (finder.evaluate().isEmpty) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
        continue;
      }
      final rect = tester.getRect(target);
      if (rect.top >= -1 && rect.bottom <= surface.height + 1) {
        return;
      }
      await tester.ensureVisible(target);
    }
    await tester.pumpAndSettle();
  }

  Future<void> driveToOutcome(
    WidgetTester tester, {
    required String availableLabel,
    required String priceHint,
    required String sendLabel,
  }) async {
    await setSurface(tester);
    await tester.pumpWidget(
      testHarness(
        PatientRequestDetailsPage(
          requestId: 'req-001',
          onOpenChosenOrder: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final chip = find.text(availableLabel);
    await reveal(tester, chip);
    await tester.ensureVisible(chip.first);
    await tester.pumpAndSettle();
    await tester.tap(chip.first);
    await tester.pumpAndSettle();
    final priceField = find.widgetWithText(TextFormField, priceHint);
    await reveal(tester, priceField);
    await tester.enterText(priceField, '250');
    await tester.pumpAndSettle();
    final sendButton = find.text(sendLabel);
    await reveal(tester, sendButton);
    await tester.ensureVisible(sendButton.first);
    await tester.pumpAndSettle();
    await tester.tap(sendButton.first);
    await tester.pumpAndSettle();
  }

  Finder buttonWith(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(AppButton));

  void expectGap(
    WidgetTester tester,
    Finder above,
    Finder below,
    double expected,
    String label,
  ) {
    final gap = tester.getRect(below).top - tester.getRect(above).bottom;
    expect(gap, closeTo(expected, 0.6), reason: label);
  }

  testWidgets('send success shows 200x160 illustration with design gaps', (
    tester,
  ) async {
    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
    await resetDependencies();
    registerPatientRequestModule();
    addTearDown(resetDependencies);

    await driveToOutcome(
      tester,
      availableLabel: l10n.availabilityFull,
      priceHint: l10n.prescriptionPriceHint,
      sendLabel: l10n.sendOfferAction,
    );

    expect(find.text(l10n.sendSuccessTitle), findsOneWidget);

    final illustration = find.byWidgetPredicate(
      (widget) => widget is SvgPicture,
    );
    expect(illustration, findsOneWidget, reason: 'send success illustration');
    expect(tester.getSize(illustration), const Size(200, 160));
    expect(
      find.ancestor(of: illustration, matching: find.byType(ExcludeSemantics)),
      findsWidgets,
      reason: 'illustration must be decorative for screen readers',
    );

    final title = find.text(l10n.sendSuccessTitle);
    final message = find.text(l10n.sendSuccessMessage);
    final primary = buttonWith(l10n.viewRequestAction);
    final secondary = buttonWith(l10n.backToOffersAction);

    expectGap(tester, illustration, title, 16, 'illustration to title');
    expectGap(tester, title, message, 12, 'title to message');
    expectGap(tester, message, primary, 40, 'message to primary');
    expectGap(tester, primary, secondary, 16, 'primary to secondary');
    expect(
      tester.getSize(secondary).height,
      greaterThanOrEqualTo(48),
      reason: 'secondary tap target',
    );
  });

  testWidgets('send failure shows 200x160 illustration with design gaps', (
    tester,
  ) async {
    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(
      _FailFirstSendRepository(MockPatientRequestRepository()),
    );
    registerPatientRequestModule();
    addTearDown(resetDependencies);

    await driveToOutcome(
      tester,
      availableLabel: l10n.availabilityFull,
      priceHint: l10n.prescriptionPriceHint,
      sendLabel: l10n.sendOfferAction,
    );

    expect(find.text(l10n.sendFailureTitle), findsOneWidget);

    final illustration = find.byWidgetPredicate(
      (widget) => widget is SvgPicture,
    );
    expect(illustration, findsOneWidget, reason: 'send failure illustration');
    expect(tester.getSize(illustration), const Size(200, 160));
    expect(
      find.ancestor(of: illustration, matching: find.byType(ExcludeSemantics)),
      findsWidgets,
      reason: 'illustration must be decorative for screen readers',
    );

    final title = find.text(l10n.sendFailureTitle);
    final message = find.text(l10n.sendFailureMessage);
    final primary = buttonWith(l10n.retrySendAction);
    final secondary = buttonWith(l10n.actionCancel);

    expectGap(tester, illustration, title, 16, 'illustration to title');
    expectGap(tester, title, message, 12, 'title to message');
    expectGap(tester, message, primary, 40, 'message to primary');
    expectGap(tester, primary, secondary, 16, 'primary to secondary');
    expect(
      tester.getSize(secondary).height,
      greaterThanOrEqualTo(48),
      reason: 'secondary tap target',
    );
  });
}
