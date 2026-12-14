import '../../error/failure.dart';

/// What a screen is currently showing for one piece of data.
///
/// Five cases, and `empty` is one of them. A successful request that returned
/// no rows is not the same thing as a successful request that returned rows,
/// and collapsing the two into `success(<T>[])` pushes an `if (items.isEmpty)`
/// into every screen — which is how one list ends up with an illustration and
/// another with a blank page. Making it a case means the screen cannot forget.
///
/// Sealed, so a `switch` over it is exhaustive and adding a sixth case is a
/// compile error everywhere it matters rather than a silent default branch.
sealed class ViewState<T> {
  const ViewState();

  /// Nothing has been asked for yet. Distinct from [ViewLoading] so a screen
  /// can show its frame before the first request rather than a spinner.
  const factory ViewState.initial() = ViewInitial<T>;

  /// A request is in flight and there is nothing to show yet.
  const factory ViewState.loading() = ViewLoading<T>;

  /// The request succeeded and returned something.
  const factory ViewState.success(T data) = ViewSuccess<T>;

  /// The request succeeded and there is nothing to show.
  const factory ViewState.empty() = ViewEmpty<T>;

  /// The request failed.
  const factory ViewState.failure(Failure failure) = ViewFailure<T>;

  bool get isLoading => this is ViewLoading<T>;

  bool get isSuccess => this is ViewSuccess<T>;

  bool get isEmpty => this is ViewEmpty<T>;

  bool get isFailure => this is ViewFailure<T>;

  /// The data when there is some, otherwise `null`.
  T? get dataOrNull => switch (this) {
    ViewSuccess<T>(:final data) => data,
    ViewInitial<T>() ||
    ViewLoading<T>() ||
    ViewEmpty<T>() ||
    ViewFailure<T>() => null,
  };

  /// The failure when there is one, otherwise `null`.
  Failure? get failureOrNull => switch (this) {
    ViewFailure<T>(:final failure) => failure,
    ViewInitial<T>() ||
    ViewLoading<T>() ||
    ViewSuccess<T>() ||
    ViewEmpty<T>() => null,
  };

  /// Collapses every case into one value.
  ///
  /// This is what keeps the `switch` out of widgets: a screen states what each
  /// case looks like and the compiler checks that it stated all five.
  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(T data) success,
    required R Function() empty,
    required R Function(Failure failure) failure,
  }) => switch (this) {
    ViewInitial<T>() => initial(),
    ViewLoading<T>() => loading(),
    ViewSuccess<T>(:final data) => success(data),
    ViewEmpty<T>() => empty(),
    ViewFailure<T>(failure: final value) => failure(value),
  };

  /// Transforms the data, leaving every other case as it is.
  ViewState<R> map<R>(R Function(T data) transform) => switch (this) {
    ViewInitial<T>() => ViewInitial<R>(),
    ViewLoading<T>() => ViewLoading<R>(),
    ViewSuccess<T>(:final data) => ViewSuccess<R>(transform(data)),
    ViewEmpty<T>() => ViewEmpty<R>(),
    ViewFailure<T>(:final failure) => ViewFailure<R>(failure),
  };
}

final class ViewInitial<T> extends ViewState<T> {
  const ViewInitial();

  @override
  bool operator ==(Object other) => other is ViewInitial<T>;

  @override
  int get hashCode => (ViewInitial<T>).hashCode;
}

final class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();

  @override
  bool operator ==(Object other) => other is ViewLoading<T>;

  @override
  int get hashCode => (ViewLoading<T>).hashCode;
}

final class ViewSuccess<T> extends ViewState<T> {
  const ViewSuccess(this.data);

  final T data;

  @override
  bool operator ==(Object other) =>
      other is ViewSuccess<T> && other.data == data;

  @override
  int get hashCode => Object.hash(ViewSuccess<T>, data);
}

final class ViewEmpty<T> extends ViewState<T> {
  const ViewEmpty();

  @override
  bool operator ==(Object other) => other is ViewEmpty<T>;

  @override
  int get hashCode => (ViewEmpty<T>).hashCode;
}

final class ViewFailure<T> extends ViewState<T> {
  const ViewFailure(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      other is ViewFailure<T> && other.failure == failure;

  @override
  int get hashCode => Object.hash(ViewFailure<T>, failure);
}

/// Builds the right [ViewState] for a list, choosing `empty` over `success`.
///
/// Every list-bearing cubit makes this decision, so it is made once here.
extension ViewStateFromList on List<Object?> {
  ViewState<List<E>> toViewState<E>() {
    final items = cast<E>();
    return items.isEmpty
        ? ViewState<List<E>>.empty()
        : ViewState.success(items);
  }
}
