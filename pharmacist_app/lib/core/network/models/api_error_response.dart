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
/// **The contract is not published yet.** When it is, adjust the [JsonKey]
/// names here; nothing else should have to change, because no call site reads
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
