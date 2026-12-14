import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/state/submission_state.dart';
import 'package:pharmacist_app/core/presentation/state/view_state.dart';

void main() {
  group('ViewState', () {
    test('each case reports itself and nothing else', () {
      const states = <ViewState<int>>[
        ViewState<int>.initial(),
        ViewState<int>.loading(),
        ViewState<int>.success(1),
        ViewState<int>.empty(),
        ViewState<int>.failure(Failure.network()),
      ];

      expect(states[1].isLoading, isTrue);
      expect(states[2].isSuccess, isTrue);
      expect(states[3].isEmpty, isTrue);
      expect(states[4].isFailure, isTrue);

      // Empty is not success. The distinction the type exists for.
      expect(states[3].isSuccess, isFalse);
      expect(states[2].isEmpty, isFalse);
    });

    test('dataOrNull and failureOrNull read only their own case', () {
      expect(const ViewState<int>.success(7).dataOrNull, 7);
      expect(const ViewState<int>.empty().dataOrNull, isNull);
      expect(const ViewState<int>.loading().dataOrNull, isNull);

      expect(
        const ViewState<int>.failure(Failure.timeout()).failureOrNull,
        isA<TimeoutFailure>(),
      );
      expect(const ViewState<int>.success(7).failureOrNull, isNull);
    });

    test('when collapses every case', () {
      String describe(ViewState<int> state) => state.when(
        initial: () => 'initial',
        loading: () => 'loading',
        success: (data) => 'success:$data',
        empty: () => 'empty',
        failure: (failure) => 'failure',
      );

      expect(describe(const ViewState<int>.initial()), 'initial');
      expect(describe(const ViewState<int>.loading()), 'loading');
      expect(describe(const ViewState<int>.success(3)), 'success:3');
      expect(describe(const ViewState<int>.empty()), 'empty');
      expect(
        describe(const ViewState<int>.failure(Failure.network())),
        'failure',
      );
    });

    test('map transforms success and preserves every other case', () {
      expect(
        const ViewState<int>.success(2).map((data) => data * 2).dataOrNull,
        4,
      );
      expect(
        const ViewState<int>.empty().map((data) => data * 2),
        isA<ViewEmpty<int>>(),
      );
      expect(
        const ViewState<int>.failure(Failure.network())
            .map((data) => data * 2)
            .failureOrNull,
        isA<NetworkFailure>(),
      );
    });

    test('states of the same case and value are equal', () {
      // So a cubit emitting the same state twice does not rebuild the screen.
      expect(const ViewState<int>.success(1), const ViewState<int>.success(1));
      expect(
        const ViewState<int>.success(1),
        isNot(const ViewState<int>.success(2)),
      );
      expect(const ViewState<int>.empty(), const ViewState<int>.empty());
      expect(
        const ViewState<int>.empty(),
        isNot(const ViewState<int>.loading()),
      );
      expect(
        const ViewState<int>.failure(Failure.network()),
        const ViewState<int>.failure(Failure.network()),
      );
    });

    test('a list becomes empty rather than a zero-length success', () {
      // The decision every list-bearing cubit makes, made once.
      expect(<int>[].toViewState<int>(), isA<ViewEmpty<List<int>>>());
      expect(<int>[1].toViewState<int>(), isA<ViewSuccess<List<int>>>());
      expect(<int>[1, 2].toViewState<int>().dataOrNull, <int>[1, 2]);
    });
  });

  group('SubmissionState', () {
    test('each case reports itself', () {
      expect(const SubmissionState.inProgress().isInProgress, isTrue);
      expect(const SubmissionState.succeeded().isSucceeded, isTrue);
      expect(const SubmissionState.failed(Failure.network()).isFailed, isTrue);
      expect(const SubmissionState.idle().isInProgress, isFalse);
    });

    test('carries the failure', () {
      expect(
        const SubmissionState.failed(Failure.forbidden()).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      expect(const SubmissionState.idle().failureOrNull, isNull);
    });

    test('when collapses every case', () {
      String describe(SubmissionState state) => state.when(
        idle: () => 'idle',
        inProgress: () => 'inProgress',
        succeeded: () => 'succeeded',
        failed: (failure) => 'failed',
      );

      expect(describe(const SubmissionState.idle()), 'idle');
      expect(describe(const SubmissionState.inProgress()), 'inProgress');
      expect(describe(const SubmissionState.succeeded()), 'succeeded');
      expect(
        describe(const SubmissionState.failed(Failure.network())),
        'failed',
      );
    });

    test('equal states are equal', () {
      expect(const SubmissionState.idle(), const SubmissionState.idle());
      expect(
        const SubmissionState.failed(Failure.network()),
        const SubmissionState.failed(Failure.network()),
      );
      expect(
        const SubmissionState.failed(Failure.network()),
        isNot(const SubmissionState.failed(Failure.timeout())),
      );
    });
  });
}
