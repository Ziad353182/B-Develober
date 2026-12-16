import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/auth/domain/entities/login_outcome.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';
import 'package:pharmacist_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacist_app/features/auth/domain/usecases/sign_in_pharmacist.dart';
import 'package:pharmacist_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:pharmacist_app/features/auth/presentation/pages/login_page.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

import '../../support/test_harness.dart';

class _FakeRepository implements AuthRepository {
  _FakeRepository(this.answer);

  Result<LoginOutcome> Function(int attempt) answer;
  int calls = 0;

  @override
  Future<Result<LoginOutcome>> signIn(
    PharmacistCredentials credentials,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return answer(calls++);
  }
}

const _active = LoginOutcome(status: PharmacistAccountStatus.active);

void main() {
  late _FakeRepository repository;

  void useDesignSurface(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(375 * 3, 1200 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  setUp(() {
    repository = _FakeRepository((_) => const Success(_active));
    serviceLocator.registerFactory<LoginCubit>(
      () => LoginCubit(signIn: SignInPharmacist(repository)),
    );
  });

  tearDown(serviceLocator.reset);

  Future<List<Object?>> pumpLogin(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    final events = <Object?>[];
    useDesignSurface(tester);

    await tester.pumpWidget(
      testHarness(
        BlocProvider<LoginCubit>(
          // The router provides the cubit above the flow's routes, so the
          // test does the same rather than letting the page own it.
          create: (_) => serviceLocator<LoginCubit>(),
          child: LoginPage(
            onSignedIn: events.add,
            onRegisterRequested: () => events.add('register'),
            onForgotPasswordRequested: () => events.add('forgot'),
          ),
        ),
        locale: locale,
      ),
    );
    await tester.pump();

    return events;
  }

  Future<void> fill(
    WidgetTester tester,
    AppLocalizations l10n, {
    String phone = '01012345678',
    String password = 'dawaa1234',
  }) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.loginPhoneHint),
      phone,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.loginPasswordHint),
      password,
    );
    await tester.pump();
  }

  for (final locale in allLocales) {
    final tag = locale.languageCode;

    testWidgets('in $tag every element the design draws is on screen', (
      tester,
    ) async {
      final l10n = await loadLocalizations(locale);
      await pumpLogin(tester, locale: locale);

      expect(find.text(l10n.loginTitle), findsOneWidget);
      expect(find.text(l10n.loginSubtitle), findsOneWidget);
      expect(find.text(l10n.loginPhoneLabel), findsOneWidget);
      expect(find.text(l10n.loginPasswordLabel), findsOneWidget);
      expect(find.text(l10n.loginForgotPassword), findsOneWidget);
      expect(find.text(l10n.loginSubmit), findsOneWidget);
      expect(find.text(l10n.loginNoAccount), findsOneWidget);
      expect(find.text(l10n.loginRegisterPharmacy), findsOneWidget);
    });

    testWidgets('in $tag the two links call back', (tester) async {
      final l10n = await loadLocalizations(locale);
      final events = await pumpLogin(tester, locale: locale);

      await tester.tap(find.text(l10n.loginForgotPassword));
      await tester.tap(find.text(l10n.loginRegisterPharmacy));
      await tester.pump();

      expect(events, <Object?>['forgot', 'register']);
    });
  }

  testWidgets('the password is obscured until the toggle is pressed', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    await pumpLogin(tester);
    await fill(tester, l10n);

    EditableText passwordField() => tester.widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'dawaa1234'),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordField().obscureText, isTrue);
    expect(findAppIcon(AppIcons.passwordShow), findsOneWidget);

    await tester.tap(findAppIcon(AppIcons.passwordShow));
    await tester.pump();

    expect(passwordField().obscureText, isFalse);
    // The glyph reports the state it would move to next.
    expect(findAppIcon(AppIcons.passwordHide), findsOneWidget);
    // Revealing must not disturb what was typed.
    expect(find.text('dawaa1234'), findsOneWidget);
  });

  testWidgets('the password field never offers corrections or completions', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    await pumpLogin(tester);
    await fill(tester, l10n);

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'dawaa1234'),
        matching: find.byType(EditableText),
      ),
    );

    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
  });

  testWidgets('an empty form is quiet until it is submitted', (tester) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    await pumpLogin(tester);

    expect(find.text(l10n.validationRequired), findsNothing);

    await tester.tap(find.text(l10n.loginSubmit));
    await tester.pumpAndSettle();

    // The phone reports its own rule; the password reports only that it is
    // missing, because no length rule applies to signing in.
    expect(find.text(l10n.validationRequired), findsWidgets);
    expect(repository.calls, 0);
  });

  testWidgets('the phone field rejects anything that is not a digit', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    await pumpLogin(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, l10n.loginPhoneHint),
      'ab01c0123456789',
    );
    await tester.pump();

    // Letters dropped, and no more than the eleven digits the validator
    // accepts.
    expect(find.text('01012345678'), findsOneWidget);
  });

  testWidgets('a signed-in account is handed to the caller once', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    final events = await pumpLogin(tester);
    await fill(tester, l10n);

    await tester.tap(find.text(l10n.loginSubmit));
    await tester.pump();

    // While it is in flight the button shows a spinner instead of its label.
    expect(find.text(l10n.loginSubmit), findsNothing);

    await tester.pumpAndSettle();

    expect(events, hasLength(1));
    expect((events.single! as LoginOutcome).isActive, isTrue);
    expect(repository.calls, 1);
  });

  testWidgets('a repeated tap while signing in sends one request', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    await pumpLogin(tester);
    await fill(tester, l10n);

    await tester.tap(find.text(l10n.loginSubmit));
    await tester.pump();
    // The label is gone, so the second tap goes at the spinner's position.
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
  });

  testWidgets('a retryable failure shows a banner with a retry', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    repository.answer = (attempt) => attempt == 0
        ? const FailureResult(ServerFailure(statusCode: 503))
        : const Success(_active);
    final events = await pumpLogin(tester);
    await fill(tester, l10n);

    await tester.tap(find.text(l10n.loginSubmit));
    await tester.pumpAndSettle();

    expect(find.text(l10n.loginFailedTitle), findsOneWidget);
    expect(find.text(l10n.actionRetry), findsOneWidget);

    await tester.tap(find.text(l10n.actionRetry));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(events, hasLength(1));
  });

  testWidgets('wrong credentials are reported without a retry', (
    tester,
  ) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    repository.answer = (_) => const FailureResult(
      UnauthorizedFailure(serverMessage: 'رقم الهاتف أو كلمة المرور غير صحيحة.'),
    );
    await pumpLogin(tester);
    await fill(tester, l10n);

    await tester.tap(find.text(l10n.loginSubmit));
    await tester.pumpAndSettle();

    // The backend's own sentence, not a bundled one.
    expect(find.text('رقم الهاتف أو كلمة المرور غير صحيحة.'), findsOneWidget);
    expect(find.text(l10n.actionRetry), findsNothing);
  });

  testWidgets('a form reopened on a living cubit still holds what was typed', (
    tester,
  ) async {
    final cubit = LoginCubit(signIn: SignInPharmacist(repository))
      ..phoneChanged('01012345678')
      ..passwordChanged('dawaa1234');
    addTearDown(cubit.close);
    useDesignSurface(tester);

    await tester.pumpWidget(
      testHarness(
        BlocProvider<LoginCubit>.value(
          value: cubit,
          child: LoginPage(
            onSignedIn: (_) {},
            onRegisterRequested: () {},
            onForgotPasswordRequested: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('01012345678'), findsOneWidget);
    expect(find.text('dawaa1234'), findsOneWidget);
  });

  testWidgets('the Arabic screen lays out right to left', (tester) async {
    await pumpLogin(tester);

    expect(
      Directionality.of(tester.element(find.byType(AppScaffold))),
      TextDirection.rtl,
    );
  });

  testWidgets('the English screen lays out left to right', (tester) async {
    await pumpLogin(tester, locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byType(AppScaffold))),
      TextDirection.ltr,
    );
  });
}
