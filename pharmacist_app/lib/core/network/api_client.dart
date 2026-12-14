import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'interceptors/idempotency_interceptor.dart';
import 'network_exception_mapper.dart';
import 'upload/upload_file.dart';

/// Thin transport wrapper over [Dio].
///
/// One responsibility: issue the request and surface a typed `AppException` on
/// failure. Parsing belongs to the data sources, so this class stays free of
/// model knowledge — which is also why it compiles against no API contract.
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

  /// POST. [idempotencyKey] pins the key instead of letting the interceptor
  /// mint one — pass the key from a previous attempt when the user taps a retry
  /// button themselves, so the backend recognises it as the same operation.
  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    String? idempotencyKey,
  }) => _send<T>(
    () => _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: _optionsFor(idempotencyKey),
    ),
  );

  Future<T> put<T>(
    String path, {
    Object? data,
    CancelToken? cancelToken,
    String? idempotencyKey,
  }) => _send<T>(
    () => _dio.put<T>(
      path,
      data: data,
      cancelToken: cancelToken,
      options: _optionsFor(idempotencyKey),
    ),
  );

  Future<T> patch<T>(
    String path, {
    Object? data,
    CancelToken? cancelToken,
    String? idempotencyKey,
  }) => _send<T>(
    () => _dio.patch<T>(
      path,
      data: data,
      cancelToken: cancelToken,
      options: _optionsFor(idempotencyKey),
    ),
  );

  Future<T> delete<T>(
    String path, {
    Object? data,
    CancelToken? cancelToken,
    String? idempotencyKey,
  }) => _send<T>(
    () => _dio.delete<T>(
      path,
      data: data,
      cancelToken: cancelToken,
      options: _optionsFor(idempotencyKey),
    ),
  );

  /// Uploads one or more files as multipart, with the rest of the form.
  ///
  /// Files arrive as [UploadFile], which holds bytes — a prescription is never
  /// read from or written to disk. Progress is reported so the pharmacist sees
  /// a photograph going up rather than a frozen screen, and [cancelToken] lets
  /// them abandon it: on a pharmacy's connection an upload can take a while,
  /// and a cancel that does not work is worse than no cancel.
  Future<T> upload<T>(
    String path, {
    required Map<String, UploadFile> files,
    Map<String, dynamic> fields = const <String, dynamic>{},
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    String? idempotencyKey,
  }) {
    final formData = FormData.fromMap(<String, dynamic>{
      ...fields,
      for (final entry in files.entries)
        entry.key: MultipartFile.fromBytes(
          entry.value.bytes,
          filename: entry.value.filename,
          contentType: DioMediaType.parse(entry.value.contentType),
        ),
    });

    return _send<T>(
      () => _dio.post<T>(
        path,
        data: formData,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        options: _optionsFor(idempotencyKey),
      ),
    );
  }

  /// Downloads a file into memory.
  ///
  /// Returns bytes rather than writing to a path, for the same reason
  /// [UploadFile] carries bytes: a downloaded prescription must not be left on
  /// the device. A caller that genuinely needs a file on disk — an exported
  /// report the pharmacist asked to keep — should write it itself, where the
  /// decision is visible.
  Future<Uint8List> download(
    String path, {
    Map<String, dynamic>? queryParameters,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const <int>[]);
    } on DioException catch (exception) {
      throw _mapper.map(exception);
    }
  }

  /// Carries a pinned idempotency key through to the interceptor.
  Options? _optionsFor(String? idempotencyKey) => idempotencyKey == null
      ? null
      : Options(
          extra: <String, dynamic>{
            IdempotencyInterceptor.extraKey: idempotencyKey,
          },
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
