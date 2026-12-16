import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/network/upload/upload_file.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/registration/data/datasources/registration_fields.dart';
import 'package:pharmacist_app/features/registration/domain/entities/pharmacy_registration.dart';
import 'package:pharmacist_app/features/registration/domain/entities/registration_outcome.dart';
import 'package:pharmacist_app/features/registration/domain/repositories/registration_repository.dart';
import 'package:pharmacist_app/features/registration/domain/services/licence_document_picker.dart';
import 'package:pharmacist_app/features/registration/domain/usecases/submit_pharmacy_registration.dart';
import 'package:pharmacist_app/features/registration/presentation/cubit/registration_cubit.dart';
import 'package:pharmacist_app/features/registration/presentation/pages/pharmacy_registration_page.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

import '../../support/test_harness.dart';

class _FakeRepository implements RegistrationRepository {
  _FakeRepository(this.answer);

  Result<RegistrationOutcome> Function(int attempt) answer;
  int calls = 0;

  @override
  Future<Result<RegistrationOutcome>> submit(
    PharmacyRegistration registration,
  ) async {
    // A frame's delay, so the loading state exists to be asserted on.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return answer(calls++);
  }
}

class _FakePicker implements LicenceDocumentPicker {
  _FakePicker(this.result);

  UploadFile? result;

  @override
  Future<UploadFile?> pick() async => result;
}

const _underReview = RegistrationOutcome(
  status: RegistrationStatus.underReview,
  reference: 'TEST-1',
);

void main() {
  late _FakeRepository repository;
  late _FakePicker picker;

  /// Gives the test a surface the size of the design's frame, tall enough
  /// that the whole form is laid out. Without it every widget below 600
  /// logical pixels is outside the viewport and cannot be tapped.
  void useDesignSurface(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(375 * 3, 1500 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  setUp(() {
    repository = _FakeRepository((_) => const Success(_underReview));
    picker = _FakePicker(null);

    // The page resolves its cubit from the locator, so the fakes go in there
    // rather than into the widget.
    serviceLocator.registerFactory<RegistrationCubit>(
      () => RegistrationCubit(
        submitRegistration: SubmitPharmacyRegistration(repository),
        licencePicker: picker,
      ),
    );
  });

  tearDown(serviceLocator.reset);

  Future<RegistrationOutcome?> pumpForm(
    WidgetTester tester, {
    required Locale locale,
    VoidCallback? onSignIn,
  }) async {
    RegistrationOutcome? submitted;
    useDesignSurface(tester);

    await tester.pumpWidget(
      testHarness(
        BlocProvider<RegistrationCubit>(
          // The router provides the cubit above the flow's three routes, so
          // the test does the same rather than letting the page own it.
          create: (_) => serviceLocator<RegistrationCubit>(),
          child: PharmacyRegistrationPage(
            onSubmitted: (outcome) => submitted = outcome,
            onSignInRequested: onSignIn ?? () {},
          ),
        ),
        locale: locale,
      ),
    );
    await tester.pump();

    return submitted;
  }

  /// Fills every required field with something the validators accept.
  Future<void> fill(WidgetTester tester, AppLocalizations l10n) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.registrationPharmacyNameHint),
      'صيدلية النور',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.registrationPharmacistNameHint),
      'منة علوان',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.registrationPhoneHint),
      '01012345678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.registrationLicenceNumberHint),
      '12345',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.registrationPasswordHint),
      'Passw0rd!',
    );
    await tester.pump();
  }

  for (final locale in allLocales) {
    final language = locale.languageCode;

    group('in $language', () {
      testWidgets('it draws the form the design specifies', (tester) async {
        final l10n = await loadLocalizations(locale);
        await pumpForm(tester, locale: locale);

        expect(find.text(l10n.registrationTitle), findsOneWidget);
        expect(find.text(l10n.registrationSubtitle), findsOneWidget);

        // The five inputs, the upload box, the location card.
        expect(find.byType(TextFormField), findsNWidgets(5));
        expect(find.text(l10n.registrationLicenceUploadTitle), findsOneWidget);
        expect(find.text(l10n.registrationLocationTitle), findsOneWidget);

        expect(find.text(l10n.registrationTermsAgreement), findsOneWidget);
        expect(find.text(l10n.registrationSubmit), findsOneWidget);
        expect(find.text(l10n.registrationSignIn), findsOneWidget);
      });

      testWidgets('the submit button is dead until the terms are accepted', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);
        await pumpForm(tester, locale: locale);

        AppButton button() => tester.widget<AppButton>(
          find.widgetWithText(AppButton, l10n.registrationSubmit),
        );

        expect(button().isEnabled, isFalse);

        await tester.tap(find.byType(Checkbox));
        await tester.pump();

        expect(button().isEnabled, isTrue);
      });

      testWidgets('an empty form reports the fields it needs', (tester) async {
        final l10n = await loadLocalizations(locale);
        await pumpForm(tester, locale: locale);

        await tester.tap(find.byType(Checkbox));
        await tester.pump();
        await tester.tap(find.text(l10n.registrationSubmit));
        await tester.pump();

        // Four required text fields and the licence file: the licence number
        // is required too, so five messages in all.
        expect(find.text(l10n.validationRequired), findsWidgets);
        expect(repository.calls, 0, reason: 'nothing was sent');
      });

      testWidgets('a filled form submits, shows progress and reports back', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);
        RegistrationOutcome? submitted;
        useDesignSurface(tester);

        await tester.pumpWidget(
          testHarness(
            BlocProvider<RegistrationCubit>(
              create: (_) => serviceLocator<RegistrationCubit>(),
              child: PharmacyRegistrationPage(
                onSubmitted: (outcome) => submitted = outcome,
                onSignInRequested: () {},
              ),
            ),
            locale: locale,
          ),
        );
        await tester.pump();

        picker.result = UploadFile(
          bytes: Uint8List.fromList(<int>[1]),
          filename: 'licence.pdf',
          contentType: 'application/pdf',
        );

        await fill(tester, l10n);
        await tester.tap(find.text(l10n.registrationLicenceUploadTitle));
        await tester.pump();
        await tester.pump();
        expect(find.text('licence.pdf'), findsOneWidget);

        await tester.tap(find.byType(Checkbox));
        await tester.pump();
        await tester.tap(find.text(l10n.registrationSubmit));
        await tester.pump();

        // In flight: the button shows its own loader and no longer its label.
        expect(
          tester.widget<AppButton>(find.byType(AppButton).first).isLoading,
          isTrue,
        );

        await tester.pump(const Duration(milliseconds: 40));
        await tester.pump();

        expect(submitted, _underReview);
        expect(repository.calls, 1);
      });

      testWidgets('a failure is shown and the form can be sent again', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);
        repository.answer = (attempt) => attempt == 0
            ? const FailureResult<RegistrationOutcome>(
                Failure.server(statusCode: 503),
              )
            : const Success(_underReview);

        RegistrationOutcome? submitted;
        useDesignSurface(tester);
        await tester.pumpWidget(
          testHarness(
            BlocProvider<RegistrationCubit>(
              create: (_) => serviceLocator<RegistrationCubit>(),
              child: PharmacyRegistrationPage(
                onSubmitted: (outcome) => submitted = outcome,
                onSignInRequested: () {},
              ),
            ),
            locale: locale,
          ),
        );
        await tester.pump();

        picker.result = UploadFile(
          bytes: Uint8List.fromList(<int>[1]),
          filename: 'licence.pdf',
          contentType: 'application/pdf',
        );
        await fill(tester, l10n);
        await tester.tap(find.text(l10n.registrationLicenceUploadTitle));
        await tester.pump();
        await tester.pump();
        await tester.tap(find.byType(Checkbox));
        await tester.pump();

        await tester.tap(find.text(l10n.registrationSubmit));
        await tester.pump(const Duration(milliseconds: 40));
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text(l10n.registrationSubmitFailedTitle), findsOneWidget);
        expect(submitted, isNull);

        // The second attempt goes through, and the banner goes away.
        await tester.tap(find.text(l10n.registrationSubmit));
        await tester.pump(const Duration(milliseconds: 40));
        await tester.pump(const Duration(milliseconds: 400));

        expect(submitted, _underReview);
        expect(repository.calls, 2);
      });

      testWidgets('a field the backend rejected shows its message', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);
        repository.answer = (_) => const FailureResult<RegistrationOutcome>(
          Failure.validation(
            fieldErrors: <String, List<String>>{
              RegistrationFields.phone: <String>['رقم الهاتف مستخدم.'],
            },
          ),
        );

        await pumpForm(tester, locale: locale);
        picker.result = UploadFile(
          bytes: Uint8List.fromList(<int>[1]),
          filename: 'licence.pdf',
          contentType: 'application/pdf',
        );
        await fill(tester, l10n);
        await tester.tap(find.text(l10n.registrationLicenceUploadTitle));
        await tester.pump();
        await tester.pump();
        await tester.tap(find.byType(Checkbox));
        await tester.pump();

        await tester.tap(find.text(l10n.registrationSubmit));
        await tester.pump(const Duration(milliseconds: 40));
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('رقم الهاتف مستخدم.'), findsOneWidget);

        // Editing the field it names takes the message away.
        await tester.enterText(
          find.widgetWithText(TextFormField, '01012345678'),
          '01112345678',
        );
        await tester.pump();

        expect(find.text('رقم الهاتف مستخدم.'), findsNothing);
      });

      testWidgets('the sign-in link calls back', (tester) async {
        final l10n = await loadLocalizations(locale);
        var tapped = false;
        await pumpForm(tester, locale: locale, onSignIn: () => tapped = true);

        await tester.tap(find.text(l10n.registrationSignIn));
        await tester.pump();

        expect(tapped, isTrue);
      });
    });
  }

  testWidgets('a form reopened on a living cubit still holds what was typed', (
    tester,
  ) async {
    // The regression guard for the rejected screen's only action. Its
    // "edit the details" button returns here, and a pharmacist told to
    // correct one field must not find the other six empty — so the router
    // keeps one cubit for the whole flow and this screen reads from it
    // instead of starting blank.
    final cubit = serviceLocator<RegistrationCubit>()
      ..pharmacyNameChanged('صيدلية النور')
      ..pharmacistNameChanged('منة علوان')
      ..phoneChanged('01012345678')
      ..licenceNumberChanged('121111')
      ..termsToggled(accepted: true);
    addTearDown(cubit.close);

    tester.view
      ..physicalSize = const Size(375 * 3, 1500 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      testHarness(
        BlocProvider<RegistrationCubit>.value(
          value: cubit,
          child: PharmacyRegistrationPage(
            onSubmitted: (_) {},
            onSignInRequested: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('صيدلية النور'), findsOneWidget);
    expect(find.text('منة علوان'), findsOneWidget);
    expect(find.text('01012345678'), findsOneWidget);
    expect(find.text('121111'), findsOneWidget);
    expect(
      tester.widget<Checkbox>(find.byType(Checkbox)).value,
      isTrue,
      reason: 'the terms stay accepted too',
    );
  });

  testWidgets('the Arabic form lays out right to left', (tester) async {
    await pumpForm(tester, locale: const Locale('ar'));

    expect(
      Directionality.of(tester.element(find.byType(Form))),
      TextDirection.rtl,
    );
  });

  testWidgets('the English form lays out left to right', (tester) async {
    await pumpForm(tester, locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byType(Form))),
      TextDirection.ltr,
    );
  });
}
