import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/core/network/network_exception_mapper.dart';

/// Builds a `badResponse` the way Dio delivers one.
DioException _response(int statusCode, Object? body) {
  final options = RequestOptions(path: '/api/auth/login');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: statusCode,
      data: body,
    ),
  );
}

DioException _type(DioExceptionType type) => DioException(
  requestOptions: RequestOptions(path: '/api/auth/login'),
  type: type,
);

void main() {
  const mapper = NetworkExceptionMapper();

  group('the contract error envelope', () {
    test('a 400 becomes a ValidationException keyed by field', () {
      // The envelope exactly as the API contract defines it (section 2.5).
      final error = mapper.map(
        _response(400, <String, Object?>{
          'status': 400,
          'message': 'Validation failed.',
          'errors': <String, Object?>{
            'email': <String>['Email is required.'],
            'password': <String>['Password must be at least 8 characters.'],
          },
        }),
      );

      expect(error, isA<ValidationException>());
      final validation = error as ValidationException;
      expect(validation.fieldErrors['email'], <String>['Email is required.']);
      expect(validation.fieldErrors['password'], hasLength(1));
      expect(validation.serverMessage, 'Validation failed.');
    });

    test('a 422 is treated the same as a 400', () {
      final error = mapper.map(
        _response(422, <String, Object?>{
          'message': 'Business rule violated.',
          'errors': <String, Object?>{
            'latitude': <String>['Out of range.'],
          },
        }),
      );

      expect(error, isA<ValidationException>());
    });

    test('a 409 carrying field errors keeps them', () {
      // The regression this guards: a conflict used to become a
      // ServerException, which has no `fieldErrors`, so the one piece of
      // information the pharmacist needs — *which* field is taken — was
      // dropped and they saw a generic server error instead.
      final error = mapper.map(
        _response(409, <String, Object?>{
          'status': 409,
          'message': 'Email or phone number is already registered.',
          'errors': <String, Object?>{
            'email': <String>['Email is already in use.'],
          },
        }),
      );

      expect(error, isA<ValidationException>());
      expect((error as ValidationException).fieldErrors['email'], <String>[
        'Email is already in use.',
      ]);
    });

    test('a 409 with no field errors stays a server error', () {
      final error = mapper.map(
        _response(409, <String, Object?>{'message': 'Conflict.'}),
      );

      expect(error, isA<ServerException>());
      expect((error as ServerException).statusCode, 409);
    });

    test('a 401 becomes Unauthorized and carries the server message', () {
      // Section 3.1.7: wrong credentials and an inactive account share this
      // response, deliberately, so the app cannot tell them apart.
      final error = mapper.map(
        _response(401, <String, Object?>{
          'status': 401,
          'message': 'بيانات الدخول غير صحيحة أو الحساب غير نشط',
        }),
      );

      expect(error, isA<UnauthorizedException>());
      expect(error.serverMessage, 'بيانات الدخول غير صحيحة أو الحساب غير نشط');
    });

    test('a 403 becomes Forbidden', () {
      expect(
        mapper.map(_response(403, <String, Object?>{'message': 'No.'})),
        isA<ForbiddenException>(),
      );
    });

    test('a 423 keeps its status code for the screen to read', () {
      // Locked accounts (section 3.1.7). No dedicated type: the status code
      // is what distinguishes it, and it must survive the mapping.
      final error = mapper.map(
        _response(423, <String, Object?>{'message': 'الحساب مقفول مؤقتًا'}),
      );

      expect(error, isA<ServerException>());
      expect((error as ServerException).statusCode, 423);
    });

    test('a 500 becomes a server error', () {
      final error = mapper.map(_response(500, null));
      expect((error as ServerException).statusCode, 500);
    });

    test('a body that does not follow the envelope does not throw', () {
      expect(
        mapper.map(_response(400, '<html>Gateway</html>')),
        isA<ValidationException>(),
      );
      expect(mapper.map(_response(500, null)), isA<ServerException>());
    });
  });

  group('transport failures', () {
    test('each timeout kind becomes a TimeoutException', () {
      for (final type in <DioExceptionType>[
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          mapper.map(_type(type)),
          isA<TimeoutException>(),
          reason: '$type',
        );
      }
    });

    test('a dead connection becomes a NetworkException', () {
      expect(
        mapper.map(_type(DioExceptionType.connectionError)),
        isA<NetworkException>(),
      );
    });

    test('a cancellation gets its own type, not an error', () {
      expect(
        mapper.map(_type(DioExceptionType.cancel)),
        isA<CancelledException>(),
      );
    });

    test('a rejected certificate is a network failure', () {
      expect(
        mapper.map(_type(DioExceptionType.badCertificate)),
        isA<NetworkException>(),
      );
    });
  });
}
