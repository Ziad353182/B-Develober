// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {

 String? get debugMessage;
/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureCopyWith<Failure> get copyWith => _$FailureCopyWithImpl<Failure>(this as Failure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Failure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure&&(identical(other.debugMessage, _this.debugMessage) || other.debugMessage == _this.debugMessage));
}


@override
int get hashCode {
  final _this = this as Failure;
  return Object.hash(runtimeType,_this.debugMessage);
}

@override
String toString() {
  final _this = this as Failure;
  return 'Failure(debugMessage: ${_this.debugMessage})';
}


}

/// @nodoc
abstract mixin class $FailureCopyWith<$Res>  {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) _then) = _$FailureCopyWithImpl;
@useResult
$Res call({
 String? debugMessage
});




}
/// @nodoc
class _$FailureCopyWithImpl<$Res>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._self, this._then);

  final Failure _self;
  final $Res Function(Failure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? debugMessage = freezed,}) {
  return _then(_self.copyWith(
debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NetworkFailure value)?  network,TResult Function( TimeoutFailure value)?  timeout,TResult Function( ServerFailure value)?  server,TResult Function( UnauthorizedFailure value)?  unauthorized,TResult Function( ForbiddenFailure value)?  forbidden,TResult Function( ValidationFailure value)?  validation,TResult Function( CacheFailure value)?  cache,TResult Function( CancelledFailure value)?  cancelled,TResult Function( UnexpectedFailure value)?  unexpected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case TimeoutFailure() when timeout != null:
return timeout(_that);case ServerFailure() when server != null:
return server(_that);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that);case ForbiddenFailure() when forbidden != null:
return forbidden(_that);case ValidationFailure() when validation != null:
return validation(_that);case CacheFailure() when cache != null:
return cache(_that);case CancelledFailure() when cancelled != null:
return cancelled(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NetworkFailure value)  network,required TResult Function( TimeoutFailure value)  timeout,required TResult Function( ServerFailure value)  server,required TResult Function( UnauthorizedFailure value)  unauthorized,required TResult Function( ForbiddenFailure value)  forbidden,required TResult Function( ValidationFailure value)  validation,required TResult Function( CacheFailure value)  cache,required TResult Function( CancelledFailure value)  cancelled,required TResult Function( UnexpectedFailure value)  unexpected,}){
final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that);case TimeoutFailure():
return timeout(_that);case ServerFailure():
return server(_that);case UnauthorizedFailure():
return unauthorized(_that);case ForbiddenFailure():
return forbidden(_that);case ValidationFailure():
return validation(_that);case CacheFailure():
return cache(_that);case CancelledFailure():
return cancelled(_that);case UnexpectedFailure():
return unexpected(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NetworkFailure value)?  network,TResult? Function( TimeoutFailure value)?  timeout,TResult? Function( ServerFailure value)?  server,TResult? Function( UnauthorizedFailure value)?  unauthorized,TResult? Function( ForbiddenFailure value)?  forbidden,TResult? Function( ValidationFailure value)?  validation,TResult? Function( CacheFailure value)?  cache,TResult? Function( CancelledFailure value)?  cancelled,TResult? Function( UnexpectedFailure value)?  unexpected,}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case TimeoutFailure() when timeout != null:
return timeout(_that);case ServerFailure() when server != null:
return server(_that);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that);case ForbiddenFailure() when forbidden != null:
return forbidden(_that);case ValidationFailure() when validation != null:
return validation(_that);case CacheFailure() when cache != null:
return cache(_that);case CancelledFailure() when cancelled != null:
return cancelled(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? debugMessage)?  network,TResult Function( String? debugMessage)?  timeout,TResult Function( int? statusCode,  String? errorCode,  String? serverMessage,  String? debugMessage)?  server,TResult Function( String? errorCode,  String? serverMessage,  String? debugMessage)?  unauthorized,TResult Function( String? errorCode,  String? serverMessage,  String? debugMessage)?  forbidden,TResult Function( Map<String, List<String>> fieldErrors,  String? errorCode,  String? serverMessage,  String? debugMessage)?  validation,TResult Function( String? debugMessage)?  cache,TResult Function( String? debugMessage)?  cancelled,TResult Function( String? debugMessage)?  unexpected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that.debugMessage);case TimeoutFailure() when timeout != null:
return timeout(_that.debugMessage);case ServerFailure() when server != null:
return server(_that.statusCode,_that.errorCode,_that.serverMessage,_that.debugMessage);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that.errorCode,_that.serverMessage,_that.debugMessage);case ForbiddenFailure() when forbidden != null:
return forbidden(_that.errorCode,_that.serverMessage,_that.debugMessage);case ValidationFailure() when validation != null:
return validation(_that.fieldErrors,_that.errorCode,_that.serverMessage,_that.debugMessage);case CacheFailure() when cache != null:
return cache(_that.debugMessage);case CancelledFailure() when cancelled != null:
return cancelled(_that.debugMessage);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.debugMessage);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? debugMessage)  network,required TResult Function( String? debugMessage)  timeout,required TResult Function( int? statusCode,  String? errorCode,  String? serverMessage,  String? debugMessage)  server,required TResult Function( String? errorCode,  String? serverMessage,  String? debugMessage)  unauthorized,required TResult Function( String? errorCode,  String? serverMessage,  String? debugMessage)  forbidden,required TResult Function( Map<String, List<String>> fieldErrors,  String? errorCode,  String? serverMessage,  String? debugMessage)  validation,required TResult Function( String? debugMessage)  cache,required TResult Function( String? debugMessage)  cancelled,required TResult Function( String? debugMessage)  unexpected,}) {final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that.debugMessage);case TimeoutFailure():
return timeout(_that.debugMessage);case ServerFailure():
return server(_that.statusCode,_that.errorCode,_that.serverMessage,_that.debugMessage);case UnauthorizedFailure():
return unauthorized(_that.errorCode,_that.serverMessage,_that.debugMessage);case ForbiddenFailure():
return forbidden(_that.errorCode,_that.serverMessage,_that.debugMessage);case ValidationFailure():
return validation(_that.fieldErrors,_that.errorCode,_that.serverMessage,_that.debugMessage);case CacheFailure():
return cache(_that.debugMessage);case CancelledFailure():
return cancelled(_that.debugMessage);case UnexpectedFailure():
return unexpected(_that.debugMessage);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? debugMessage)?  network,TResult? Function( String? debugMessage)?  timeout,TResult? Function( int? statusCode,  String? errorCode,  String? serverMessage,  String? debugMessage)?  server,TResult? Function( String? errorCode,  String? serverMessage,  String? debugMessage)?  unauthorized,TResult? Function( String? errorCode,  String? serverMessage,  String? debugMessage)?  forbidden,TResult? Function( Map<String, List<String>> fieldErrors,  String? errorCode,  String? serverMessage,  String? debugMessage)?  validation,TResult? Function( String? debugMessage)?  cache,TResult? Function( String? debugMessage)?  cancelled,TResult? Function( String? debugMessage)?  unexpected,}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that.debugMessage);case TimeoutFailure() when timeout != null:
return timeout(_that.debugMessage);case ServerFailure() when server != null:
return server(_that.statusCode,_that.errorCode,_that.serverMessage,_that.debugMessage);case UnauthorizedFailure() when unauthorized != null:
return unauthorized(_that.errorCode,_that.serverMessage,_that.debugMessage);case ForbiddenFailure() when forbidden != null:
return forbidden(_that.errorCode,_that.serverMessage,_that.debugMessage);case ValidationFailure() when validation != null:
return validation(_that.fieldErrors,_that.errorCode,_that.serverMessage,_that.debugMessage);case CacheFailure() when cache != null:
return cache(_that.debugMessage);case CancelledFailure() when cancelled != null:
return cancelled(_that.debugMessage);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.debugMessage);case _:
  return null;

}
}

}

/// @nodoc


class NetworkFailure implements Failure {
  const NetworkFailure({this.debugMessage});
  

@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NetworkFailureCopyWith<NetworkFailure> get copyWith => _$NetworkFailureCopyWithImpl<NetworkFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,debugMessage);
}

@override
String toString() {
    return 'Failure.network(debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $NetworkFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $NetworkFailureCopyWith(NetworkFailure value, $Res Function(NetworkFailure) _then) = _$NetworkFailureCopyWithImpl;
@override @useResult
$Res call({
 String? debugMessage
});




}
/// @nodoc
class _$NetworkFailureCopyWithImpl<$Res>
    implements $NetworkFailureCopyWith<$Res> {
  _$NetworkFailureCopyWithImpl(this._self, this._then);

  final NetworkFailure _self;
  final $Res Function(NetworkFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debugMessage = freezed,}) {
  return _then(NetworkFailure(
debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class TimeoutFailure implements Failure {
  const TimeoutFailure({this.debugMessage});
  

@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeoutFailureCopyWith<TimeoutFailure> get copyWith => _$TimeoutFailureCopyWithImpl<TimeoutFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeoutFailure&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,debugMessage);
}

@override
String toString() {
    return 'Failure.timeout(debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $TimeoutFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $TimeoutFailureCopyWith(TimeoutFailure value, $Res Function(TimeoutFailure) _then) = _$TimeoutFailureCopyWithImpl;
@override @useResult
$Res call({
 String? debugMessage
});




}
/// @nodoc
class _$TimeoutFailureCopyWithImpl<$Res>
    implements $TimeoutFailureCopyWith<$Res> {
  _$TimeoutFailureCopyWithImpl(this._self, this._then);

  final TimeoutFailure _self;
  final $Res Function(TimeoutFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debugMessage = freezed,}) {
  return _then(TimeoutFailure(
debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ServerFailure implements Failure {
  const ServerFailure({this.statusCode, this.errorCode, this.serverMessage, this.debugMessage});
  

 final  int? statusCode;
 final  String? errorCode;
 final  String? serverMessage;
@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerFailureCopyWith<ServerFailure> get copyWith => _$ServerFailureCopyWithImpl<ServerFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerFailure&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.serverMessage, serverMessage) || other.serverMessage == serverMessage)&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,statusCode,errorCode,serverMessage,debugMessage);
}

@override
String toString() {
    return 'Failure.server(statusCode: $statusCode, errorCode: $errorCode, serverMessage: $serverMessage, debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $ServerFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ServerFailureCopyWith(ServerFailure value, $Res Function(ServerFailure) _then) = _$ServerFailureCopyWithImpl;
@override @useResult
$Res call({
 int? statusCode, String? errorCode, String? serverMessage, String? debugMessage
});




}
/// @nodoc
class _$ServerFailureCopyWithImpl<$Res>
    implements $ServerFailureCopyWith<$Res> {
  _$ServerFailureCopyWithImpl(this._self, this._then);

  final ServerFailure _self;
  final $Res Function(ServerFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? statusCode = freezed,Object? errorCode = freezed,Object? serverMessage = freezed,Object? debugMessage = freezed,}) {
  return _then(ServerFailure(
statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,serverMessage: freezed == serverMessage ? _self.serverMessage : serverMessage // ignore: cast_nullable_to_non_nullable
as String?,debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UnauthorizedFailure implements Failure {
  const UnauthorizedFailure({this.errorCode, this.serverMessage, this.debugMessage});
  

 final  String? errorCode;
 final  String? serverMessage;
@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnauthorizedFailureCopyWith<UnauthorizedFailure> get copyWith => _$UnauthorizedFailureCopyWithImpl<UnauthorizedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnauthorizedFailure&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.serverMessage, serverMessage) || other.serverMessage == serverMessage)&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,errorCode,serverMessage,debugMessage);
}

@override
String toString() {
    return 'Failure.unauthorized(errorCode: $errorCode, serverMessage: $serverMessage, debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $UnauthorizedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnauthorizedFailureCopyWith(UnauthorizedFailure value, $Res Function(UnauthorizedFailure) _then) = _$UnauthorizedFailureCopyWithImpl;
@override @useResult
$Res call({
 String? errorCode, String? serverMessage, String? debugMessage
});




}
/// @nodoc
class _$UnauthorizedFailureCopyWithImpl<$Res>
    implements $UnauthorizedFailureCopyWith<$Res> {
  _$UnauthorizedFailureCopyWithImpl(this._self, this._then);

  final UnauthorizedFailure _self;
  final $Res Function(UnauthorizedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? errorCode = freezed,Object? serverMessage = freezed,Object? debugMessage = freezed,}) {
  return _then(UnauthorizedFailure(
errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,serverMessage: freezed == serverMessage ? _self.serverMessage : serverMessage // ignore: cast_nullable_to_non_nullable
as String?,debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ForbiddenFailure implements Failure {
  const ForbiddenFailure({this.errorCode, this.serverMessage, this.debugMessage});
  

 final  String? errorCode;
 final  String? serverMessage;
@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForbiddenFailureCopyWith<ForbiddenFailure> get copyWith => _$ForbiddenFailureCopyWithImpl<ForbiddenFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ForbiddenFailure&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.serverMessage, serverMessage) || other.serverMessage == serverMessage)&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,errorCode,serverMessage,debugMessage);
}

@override
String toString() {
    return 'Failure.forbidden(errorCode: $errorCode, serverMessage: $serverMessage, debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $ForbiddenFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ForbiddenFailureCopyWith(ForbiddenFailure value, $Res Function(ForbiddenFailure) _then) = _$ForbiddenFailureCopyWithImpl;
@override @useResult
$Res call({
 String? errorCode, String? serverMessage, String? debugMessage
});




}
/// @nodoc
class _$ForbiddenFailureCopyWithImpl<$Res>
    implements $ForbiddenFailureCopyWith<$Res> {
  _$ForbiddenFailureCopyWithImpl(this._self, this._then);

  final ForbiddenFailure _self;
  final $Res Function(ForbiddenFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? errorCode = freezed,Object? serverMessage = freezed,Object? debugMessage = freezed,}) {
  return _then(ForbiddenFailure(
errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,serverMessage: freezed == serverMessage ? _self.serverMessage : serverMessage // ignore: cast_nullable_to_non_nullable
as String?,debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ValidationFailure implements Failure {
  const ValidationFailure({ Map<String, List<String>> fieldErrors = const <String, List<String>>{}, this.errorCode, this.serverMessage, this.debugMessage}): _fieldErrors = fieldErrors;
  

 final  Map<String, List<String>> _fieldErrors;
@JsonKey() Map<String, List<String>> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}

 final  String? errorCode;
 final  String? serverMessage;
@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationFailureCopyWith<ValidationFailure> get copyWith => _$ValidationFailureCopyWithImpl<ValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationFailure&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.serverMessage, serverMessage) || other.serverMessage == serverMessage)&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fieldErrors),errorCode,serverMessage,debugMessage);
}

@override
String toString() {
    return 'Failure.validation(fieldErrors: $fieldErrors, errorCode: $errorCode, serverMessage: $serverMessage, debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $ValidationFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ValidationFailureCopyWith(ValidationFailure value, $Res Function(ValidationFailure) _then) = _$ValidationFailureCopyWithImpl;
@override @useResult
$Res call({
 Map<String, List<String>> fieldErrors, String? errorCode, String? serverMessage, String? debugMessage
});




}
/// @nodoc
class _$ValidationFailureCopyWithImpl<$Res>
    implements $ValidationFailureCopyWith<$Res> {
  _$ValidationFailureCopyWithImpl(this._self, this._then);

  final ValidationFailure _self;
  final $Res Function(ValidationFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fieldErrors = null,Object? errorCode = freezed,Object? serverMessage = freezed,Object? debugMessage = freezed,}) {
  return _then(ValidationFailure(
fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,serverMessage: freezed == serverMessage ? _self.serverMessage : serverMessage // ignore: cast_nullable_to_non_nullable
as String?,debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CacheFailure implements Failure {
  const CacheFailure({this.debugMessage});
  

@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CacheFailureCopyWith<CacheFailure> get copyWith => _$CacheFailureCopyWithImpl<CacheFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CacheFailure&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,debugMessage);
}

@override
String toString() {
    return 'Failure.cache(debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $CacheFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $CacheFailureCopyWith(CacheFailure value, $Res Function(CacheFailure) _then) = _$CacheFailureCopyWithImpl;
@override @useResult
$Res call({
 String? debugMessage
});




}
/// @nodoc
class _$CacheFailureCopyWithImpl<$Res>
    implements $CacheFailureCopyWith<$Res> {
  _$CacheFailureCopyWithImpl(this._self, this._then);

  final CacheFailure _self;
  final $Res Function(CacheFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debugMessage = freezed,}) {
  return _then(CacheFailure(
debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CancelledFailure implements Failure {
  const CancelledFailure({this.debugMessage});
  

@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelledFailureCopyWith<CancelledFailure> get copyWith => _$CancelledFailureCopyWithImpl<CancelledFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelledFailure&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,debugMessage);
}

@override
String toString() {
    return 'Failure.cancelled(debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $CancelledFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $CancelledFailureCopyWith(CancelledFailure value, $Res Function(CancelledFailure) _then) = _$CancelledFailureCopyWithImpl;
@override @useResult
$Res call({
 String? debugMessage
});




}
/// @nodoc
class _$CancelledFailureCopyWithImpl<$Res>
    implements $CancelledFailureCopyWith<$Res> {
  _$CancelledFailureCopyWithImpl(this._self, this._then);

  final CancelledFailure _self;
  final $Res Function(CancelledFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debugMessage = freezed,}) {
  return _then(CancelledFailure(
debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UnexpectedFailure implements Failure {
  const UnexpectedFailure({this.debugMessage});
  

@override final  String? debugMessage;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnexpectedFailureCopyWith<UnexpectedFailure> get copyWith => _$UnexpectedFailureCopyWithImpl<UnexpectedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnexpectedFailure&&(identical(other.debugMessage, debugMessage) || other.debugMessage == debugMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,debugMessage);
}

@override
String toString() {
    return 'Failure.unexpected(debugMessage: $debugMessage)';
}


}

/// @nodoc
abstract mixin class $UnexpectedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnexpectedFailureCopyWith(UnexpectedFailure value, $Res Function(UnexpectedFailure) _then) = _$UnexpectedFailureCopyWithImpl;
@override @useResult
$Res call({
 String? debugMessage
});




}
/// @nodoc
class _$UnexpectedFailureCopyWithImpl<$Res>
    implements $UnexpectedFailureCopyWith<$Res> {
  _$UnexpectedFailureCopyWithImpl(this._self, this._then);

  final UnexpectedFailure _self;
  final $Res Function(UnexpectedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debugMessage = freezed,}) {
  return _then(UnexpectedFailure(
debugMessage: freezed == debugMessage ? _self.debugMessage : debugMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
