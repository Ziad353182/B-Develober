import 'package:json_annotation/json_annotation.dart';

part 'api_error_response.g.dart';

/// Error envelope returned by the backend.
///
/// Two fields matter to the app. `error_code` is what a screen branches on; it
/// is stable and not translated. `message` is what the pharmacist reads, and the
/// backend localises it from the `Accept-Language` header the app sends — so
/// the app does not pick between an Arabic and an English field, it asks for one
/// language and gets it.
///
/// **`error_code` is not in the contract.** Version 1.0 defines the envelope
/// as `{ status, message, errors }` (section 2.5) and sends no machine
/// readable code, so [errorCode] is always null today and nothing can branch
/// on it — a screen that needs to tell two failures apart has to use the
/// status code or the keys in [errors]. The field is kept because the
/// contract's section 10 is explicitly a list of things still to be added,
/// and a code is a likely one.
///
/// [message] and [errors] do match the contract exactly. No call site reads
/// this type directly — `NetworkExceptionMapper` turns it into an
/// `AppException` immediately.
@JsonSerializable(createToJson: false)
class ApiErrorResponse {
  const ApiErrorResponse({this.message, this.errorCode, this.errors});

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorResponseFromJson(json);

  /// Localised message, safe to show to the user. Preferred over the app's own
  /// bundled string: see `FailureMessageResolver`.
  final String? message;

  /// Machine readable code used for branching.
  @JsonKey(name: 'error_code')
  final String? errorCode;

  /// Per field validation messages, keyed by field name.
  final Map<String, List<String>>? errors;
}
