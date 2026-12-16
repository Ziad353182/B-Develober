import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/network/upload/upload_file.dart';
import 'package:pharmacist_app/core/presentation/state/submission_state.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/registration/data/datasources/registration_fields.dart';
import 'package:pharmacist_app/features/registration/domain/entities/pharmacy_registration.dart';
import 'package:pharmacist_app/features/registration/domain/entities/registration_outcome.dart';
import 'package:pharmacist_app/features/registration/domain/repositories/registration_repository.dart';
import 'package:pharmacist_app/features/registration/domain/services/licence_document_picker.dart';
import 'package:pharmacist_app/features/registration/domain/usecases/submit_pharmacy_registration.dart';
import 'package:pharmacist_app/features/registration/presentation/cubit/registration_cubit.dart';

/// A repository that answers with whatever the test puts in it.
///
/// Hand written rather than generated: the project has no mocking package,
/// and one interface with one method does not justify adding one.
class _FakeRepository implements RegistrationRepository {
  _FakeRepository(this.answer);

  /// Produces the answer for each call, so a test can fail once and then
  /// succeed.
  Result<RegistrationOutcome> Function(int attempt) answer;

  int calls = 0;
  final List<PharmacyRegistration> received = <PharmacyRegistration>[];

  @override
  Future<Result<RegistrationOutcome>> submit(
    PharmacyRegistration registration,
  ) async {
    received.add(registration);
    return answer(calls++);
  }
}

class _FakePicker implements LicenceDocumentPicker {
  _FakePicker(this.result);

  UploadFile? result;
  int calls = 0;

  @override
  Future<UploadFile?> pick() async {
    calls++;
    return result;
  }
}

/// A picker that does not answer until the test lets it, so the in-progress
/// state can be observed.
class _PendingPicker implements LicenceDocumentPicker {
  final Completer<UploadFile?> completer = Completer<UploadFile?>();
  int calls = 0;

  @override
  Future<UploadFile?> pick() {
    calls++;
    return completer.future;
  }
}

UploadFile _document([String name = 'licence.pdf']) => UploadFile(
  bytes: Uint8List.fromList(<int>[1, 2, 3]),
  filename: name,
  contentType: 'application/pdf',
);

const _underReview = RegistrationOutcome(
  status: RegistrationStatus.underReview,
  reference: 'TEST-1',
);

const _rejected = RegistrationOutcome(
  status: RegistrationStatus.rejected,
  reference: 'TEST-2',
  administrationNote: 'الترخيص غير واضح',
);

void main() {
  late _FakeRepository repository;
  late _FakePicker picker;

  RegistrationCubit build() => RegistrationCubit(
    submitRegistration: SubmitPharmacyRegistration(repository),
    licencePicker: picker,
  );

  /// Fills the form with values that pass every validator, so a test about
  /// submission is not also a test about typing.
  void fill(RegistrationCubit cubit) {
    cubit
      ..pharmacyNameChanged('صيدلية النور')
      ..pharmacistNameChanged('منة علوان')
      ..phoneChanged('01012345678')
      ..licenceNumberChanged('12345')
      ..passwordChanged('Passw0rd!')
      ..termsToggled(accepted: true);
  }

  setUp(() {
    repository = _FakeRepository((_) => const Success(_underReview));
    picker = _FakePicker(null);
  });

  group('the terms gate', () {
    test('a form nobody has agreed to cannot be submitted', () {
      final cubit = build();
      addTearDown(cubit.close);

      expect(cubit.state.canSubmit, isFalse);

      cubit.termsToggled(accepted: true);
      expect(cubit.state.canSubmit, isTrue);
    });

    test('submitting without agreeing does not reach the repository', () async {
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.submit(isFormValid: true);

      expect(repository.calls, 0);
      // It does mark the attempt, which is what turns the validators on.
      expect(cubit.state.hasAttemptedSubmit, isTrue);
      expect(cubit.state.submission.isInProgress, isFalse);
    });

    test(
      'a form the validators rejected does not reach the repository',
      () async {
        final cubit = build()..termsToggled(accepted: true);
        addTearDown(cubit.close);

        await cubit.submit(isFormValid: false);

        expect(repository.calls, 0);
        expect(cubit.state.hasAttemptedSubmit, isTrue);
      },
    );
  });

  group('submission', () {
    test('an accepted registration ends under review', () async {
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);

      await cubit.submit(isFormValid: true);

      expect(cubit.state.submission.isSucceeded, isTrue);
      expect(cubit.state.outcome, _underReview);
      expect(repository.calls, 1);
    });

    test('a registration sent back carries the reviewer note', () async {
      repository.answer = (_) => const Success(_rejected);
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);

      await cubit.submit(isFormValid: true);

      expect(cubit.state.outcome?.status, RegistrationStatus.rejected);
      expect(cubit.state.outcome?.administrationNote, isNotNull);
    });

    test('the values are trimmed before they are sent', () async {
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);
      cubit.pharmacyNameChanged('  صيدلية النور  ');

      await cubit.submit(isFormValid: true);

      expect(repository.received.single.pharmacyName, 'صيدلية النور');
    });

    test('it reports progress while the request is open', () async {
      final gate = Completer<Result<RegistrationOutcome>>();
      repository.answer = (_) => throw StateError('unused');
      final cubit = RegistrationCubit(
        submitRegistration: SubmitPharmacyRegistration(
          _GatedRepository(gate.future),
        ),
        licencePicker: picker,
      );
      addTearDown(cubit.close);
      fill(cubit);

      final pending = cubit.submit(isFormValid: true);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isSubmitting, isTrue);
      expect(cubit.state.canSubmit, isFalse, reason: 'no double submission');

      gate.complete(const Success(_underReview));
      await pending;

      expect(cubit.state.isSubmitting, isFalse);
    });

    test(
      'acknowledging returns the form to rest but keeps the outcome',
      () async {
        final cubit = build();
        addTearDown(cubit.close);
        fill(cubit);

        await cubit.submit(isFormValid: true);
        cubit.acknowledgeSubmission();

        expect(cubit.state.submission, isA<SubmissionIdle>());
        expect(cubit.state.outcome, _underReview);
      },
    );
  });

  group('failures', () {
    test('a rejected payload becomes one message per field', () async {
      repository.answer = (_) => const FailureResult<RegistrationOutcome>(
        Failure.validation(
          fieldErrors: <String, List<String>>{
            RegistrationFields.licenceNumber: <String>[
              'رقم الترخيص غير مسجّل.',
              'تم تجاهل هذه الرسالة الثانية.',
            ],
            RegistrationFields.phone: <String>['رقم الهاتف مستخدم.'],
            // An empty list is a field the backend named without saying why.
            RegistrationFields.password: <String>[],
          },
        ),
      );
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);

      await cubit.submit(isFormValid: true);

      expect(cubit.state.fieldErrors, <String, String>{
        RegistrationFields.licenceNumber: 'رقم الترخيص غير مسجّل.',
        RegistrationFields.phone: 'رقم الهاتف مستخدم.',
      });
      expect(cubit.state.submission.isFailed, isTrue);
    });

    test(
      'editing a field clears the message about it, and only that one',
      () async {
        repository.answer = (_) => const FailureResult<RegistrationOutcome>(
          Failure.validation(
            fieldErrors: <String, List<String>>{
              RegistrationFields.licenceNumber: <String>['غير مسجّل'],
              RegistrationFields.phone: <String>['مستخدم'],
            },
          ),
        );
        final cubit = build();
        addTearDown(cubit.close);
        fill(cubit);
        await cubit.submit(isFormValid: true);

        cubit.licenceNumberChanged('54321');

        expect(
          cubit.state.fieldErrors.containsKey(RegistrationFields.licenceNumber),
          isFalse,
        );
        expect(
          cubit.state.fieldErrors[RegistrationFields.phone],
          'مستخدم',
          reason: 'an untouched field keeps its message',
        );
      },
    );

    test('a server failure can be retried and then succeed', () async {
      repository.answer = (attempt) => attempt == 0
          ? const FailureResult<RegistrationOutcome>(
              Failure.server(statusCode: 503),
            )
          : const Success(_underReview);
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);

      await cubit.submit(isFormValid: true);
      expect(cubit.state.submission.isFailed, isTrue);
      expect(cubit.state.outcome, isNull);

      await cubit.submit(isFormValid: true);

      expect(cubit.state.submission.isSucceeded, isTrue);
      expect(cubit.state.outcome, _underReview);
      expect(repository.calls, 2);
    });

    test(
      'a retry clears the field messages from the attempt before it',
      () async {
        repository.answer = (attempt) => attempt == 0
            ? const FailureResult<RegistrationOutcome>(
                Failure.validation(
                  fieldErrors: <String, List<String>>{
                    RegistrationFields.phone: <String>['مستخدم'],
                  },
                ),
              )
            : const Success(_underReview);
        final cubit = build();
        addTearDown(cubit.close);
        fill(cubit);

        await cubit.submit(isFormValid: true);
        await cubit.submit(isFormValid: true);

        expect(cubit.state.fieldErrors, isEmpty);
      },
    );

    test('dismissing the banner keeps what was typed', () async {
      repository.answer = (_) => const FailureResult<RegistrationOutcome>(
        Failure.server(statusCode: 500),
      );
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);
      await cubit.submit(isFormValid: true);

      cubit.dismissFailure();

      expect(cubit.state.submission, isA<SubmissionIdle>());
      expect(cubit.state.pharmacyName, 'صيدلية النور');
      expect(cubit.state.acceptedTerms, isTrue);
    });
  });

  group('the licence document', () {
    test('what the picker returns is attached', () async {
      picker.result = _document();
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.pickLicenceDocument();

      expect(cubit.state.licenceDocument?.filename, 'licence.pdf');
      expect(cubit.state.isPickingLicence, isFalse);
    });

    test('a cancelled pick leaves the box empty rather than busy', () async {
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.pickLicenceDocument();

      expect(cubit.state.licenceDocument, isNull);
      expect(cubit.state.isPickingLicence, isFalse);
    });

    test('a second pick while one is open is ignored', () async {
      final pending = _PendingPicker();
      final cubit = RegistrationCubit(
        submitRegistration: SubmitPharmacyRegistration(repository),
        licencePicker: pending,
      );
      addTearDown(cubit.close);

      final first = cubit.pickLicenceDocument();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isPickingLicence, isTrue);

      await cubit.pickLicenceDocument();
      expect(pending.calls, 1);

      pending.completer.complete(_document());
      await first;
      expect(cubit.state.licenceDocument, isNotNull);
    });

    test('removing it detaches the file', () async {
      picker.result = _document();
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.pickLicenceDocument();

      cubit.removeLicenceDocument();

      expect(cubit.state.licenceDocument, isNull);
    });

    test('the attached file is sent with the registration', () async {
      picker.result = _document();
      final cubit = build();
      addTearDown(cubit.close);
      fill(cubit);
      await cubit.pickLicenceDocument();

      await cubit.submit(isFormValid: true);

      expect(
        repository.received.single.licenceDocument?.filename,
        'licence.pdf',
      );
    });

    test('a pick that lands after the screen closed is dropped', () async {
      final pending = _PendingPicker();
      final cubit = RegistrationCubit(
        submitRegistration: SubmitPharmacyRegistration(repository),
        licencePicker: pending,
      );

      final first = cubit.pickLicenceDocument();
      await Future<void>.delayed(Duration.zero);
      await cubit.close();

      pending.completer.complete(_document());

      // No emit after close, which would throw.
      await expectLater(first, completes);
    });
  });
}

/// A repository whose answer arrives when the test's future completes.
class _GatedRepository implements RegistrationRepository {
  _GatedRepository(this._answer);

  final Future<Result<RegistrationOutcome>> _answer;

  @override
  Future<Result<RegistrationOutcome>> submit(
    PharmacyRegistration registration,
  ) => _answer;
}
