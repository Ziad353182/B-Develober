import 'package:dio/dio.dart';

import 'network_exception_mapper.dart';

/// Thin transport wrapper over [Dio].
///
/// It owns one responsibility: issue the request and surface a typed
/// `AppException` on failure. Parsing belongs to the data sources, so this
/// class stays free of model knowledge.
class ApiClient {
  const ApiClient(this._dio, [this._mapper = const NetworkExceptionMapper()]);

  final Dio _dio;
  final NetworkExceptionMapper _mapper;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) => _send<T>(
    () => _dio.get<T>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    ),
  );

  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) => _send<T>(
    () => _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    ),
  );

  Future<T> put<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _send<T>(() => _dio.put<T>(path, data: data, cancelToken: cancelToken));

  Future<T> patch<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _send<T>(() => _dio.patch<T>(path, data: data, cancelToken: cancelToken));

  Future<T> delete<T>(String path, {Object? data, CancelToken? cancelToken}) =>
      _send<T>(
        () => _dio.delete<T>(path, data: data, cancelToken: cancelToken),
      );

  /// Uploads multipart data, used for licence, prescription and sheet uploads.
  Future<T> upload<T>(
    String path, {
    required FormData formData,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) => _send<T>(
    () => _dio.post<T>(
      path,
      data: formData,
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
    ),
  );

  /// Runs [request] and converts any [DioException] into an `AppException`.
  Future<T> _send<T>(Future<Response<T>> Function() request) async {
    try {
      final response = await request();
      return response.data as T;
    } on DioException catch (exception) {
      throw _mapper.map(exception);
    }
  }
}
