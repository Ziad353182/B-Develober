import 'bootstrap.dart';

/// Entry point for every environment.
///
/// The environment is chosen at build time with
/// `--dart-define-from-file=config/<environment>.json`, so one entry point
/// serves development, staging and production without duplicated code.
Future<void> main() async => bootstrap();
