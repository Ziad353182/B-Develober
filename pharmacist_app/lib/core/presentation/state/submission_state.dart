import '../../error/failure.dart';

/// What an action the user started is currently doing.
///
/// Kept apart from `ViewState` because the two answer different questions at
/// the same time. A pharmacist looking at an order (a loaded `ViewState`) can
/// tap "accept" and have that request in flight: the screen must keep showing
/// the order while the button shows a spinner. One state object cannot be both
/// "loaded" and "loading" without a flag, and that flag is this type.
sealed class SubmissionState {
  const SubmissionState();

  /// Nothing has been submitted, or the last result has been acknowledged.
  const factory SubmissionState.idle() = SubmissionIdle;

  /// The request is in flight. The control that started it must be disabled.
  const factory SubmissionState.inProgress() = SubmissionInProgress;

  /// The request succeeded. Usually consumed once — to show a snack bar or to
  /// navigate — and then reset to [SubmissionIdle].
  const factory SubmissionState.succeeded() = SubmissionSucceeded;

  /// The request failed.
  const factory SubmissionState.failed(Failure failure) = SubmissionFailed;

  bool get isInProgress => this is SubmissionInProgress;

  bool get isSucceeded => this is SubmissionSucceeded;

  bool get isFailed => this is SubmissionFailed;

  Failure? get failureOrNull => switch (this) {
    SubmissionFailed(:final failure) => failure,
    SubmissionIdle() || SubmissionInProgress() || SubmissionSucceeded() => null,
  };

  R when<R>({
    required R Function() idle,
    required R Function() inProgress,
    required R Function() succeeded,
    required R Function(Failure failure) failed,
  }) => switch (this) {
    SubmissionIdle() => idle(),
    SubmissionInProgress() => inProgress(),
    SubmissionSucceeded() => succeeded(),
    SubmissionFailed(:final failure) => failed(failure),
  };
}

final class SubmissionIdle extends SubmissionState {
  const SubmissionIdle();

  @override
  bool operator ==(Object other) => other is SubmissionIdle;

  @override
  int get hashCode => (SubmissionIdle).hashCode;
}

final class SubmissionInProgress extends SubmissionState {
  const SubmissionInProgress();

  @override
  bool operator ==(Object other) => other is SubmissionInProgress;

  @override
  int get hashCode => (SubmissionInProgress).hashCode;
}

final class SubmissionSucceeded extends SubmissionState {
  const SubmissionSucceeded();

  @override
  bool operator ==(Object other) => other is SubmissionSucceeded;

  @override
  int get hashCode => (SubmissionSucceeded).hashCode;
}

final class SubmissionFailed extends SubmissionState {
  const SubmissionFailed(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      other is SubmissionFailed && other.failure == failure;

  @override
  int get hashCode => Object.hash(SubmissionFailed, failure);
}
