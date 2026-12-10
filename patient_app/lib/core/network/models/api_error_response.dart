import 'package:json_annotation/json_annotation.dart';

part 'api_error_response.g.dart';

/// Error envelope returned by the backend.
///
/// The field names follow the agreed API contract; adjust the
/// [JsonKey] annotations once the contract is published, not the call sites.
@JsonSerializable(createToJson: false)
class ApiErrorResponse {
  const ApiErrorResponse({this.message, this.code, this.errors});

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorResponseFromJson(json);

  /// Human readable message, safe to show to the user.
  final String? message;

  /// Machine readable error code used for branching.
  final String? code;

  /// Per field validation messages, keyed by field name.
  final Map<String, List<String>>? errors;
}
