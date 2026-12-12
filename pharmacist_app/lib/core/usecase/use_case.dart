import '../result/result.dart';

/// A single unit of application behaviour, invoked by the presentation layer.
///
/// One class per operation keeps controllers thin and the behaviour testable
/// in isolation from both the UI and the data sources.
abstract interface class UseCase<Output, Input> {
  Future<Result<Output>> call(Input input);
}

/// A [UseCase] that needs no input.
abstract interface class NoParamsUseCase<Output> {
  Future<Result<Output>> call();
}

/// Marker for the input of a use case that takes no arguments.
class NoParams {
  const NoParams();
}
