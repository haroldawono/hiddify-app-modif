// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileFailure()';
}


}

/// @nodoc
class $ProfileFailureCopyWith<$Res>  {
$ProfileFailureCopyWith(ProfileFailure _, $Res Function(ProfileFailure) __);
}


/// Adds pattern-matching-related methods to [ProfileFailure].
extension ProfileFailurePatterns on ProfileFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ProfileUnexpectedFailure value)?  unexpected,TResult Function( ProfileNotFoundFailure value)?  notFound,TResult Function( ProfileInvalidUrlFailure value)?  invalidUrl,TResult Function( ProfileInvalidConfigFailure value)?  invalidConfig,TResult Function( ProfileDownloadFailure value)?  download,TResult Function( ProfileCancelByUserFailure value)?  cancelByUser,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ProfileUnexpectedFailure() when unexpected != null:
return unexpected(_that);case ProfileNotFoundFailure() when notFound != null:
return notFound(_that);case ProfileInvalidUrlFailure() when invalidUrl != null:
return invalidUrl(_that);case ProfileInvalidConfigFailure() when invalidConfig != null:
return invalidConfig(_that);case ProfileDownloadFailure() when download != null:
return download(_that);case ProfileCancelByUserFailure() when cancelByUser != null:
return cancelByUser(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ProfileUnexpectedFailure value)  unexpected,required TResult Function( ProfileNotFoundFailure value)  notFound,required TResult Function( ProfileInvalidUrlFailure value)  invalidUrl,required TResult Function( ProfileInvalidConfigFailure value)  invalidConfig,required TResult Function( ProfileDownloadFailure value)  download,required TResult Function( ProfileCancelByUserFailure value)  cancelByUser,}){
final _that = this;
switch (_that) {
case ProfileUnexpectedFailure():
return unexpected(_that);case ProfileNotFoundFailure():
return notFound(_that);case ProfileInvalidUrlFailure():
return invalidUrl(_that);case ProfileInvalidConfigFailure():
return invalidConfig(_that);case ProfileDownloadFailure():
return download(_that);case ProfileCancelByUserFailure():
return cancelByUser(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ProfileUnexpectedFailure value)?  unexpected,TResult? Function( ProfileNotFoundFailure value)?  notFound,TResult? Function( ProfileInvalidUrlFailure value)?  invalidUrl,TResult? Function( ProfileInvalidConfigFailure value)?  invalidConfig,TResult? Function( ProfileDownloadFailure value)?  download,TResult? Function( ProfileCancelByUserFailure value)?  cancelByUser,}){
final _that = this;
switch (_that) {
case ProfileUnexpectedFailure() when unexpected != null:
return unexpected(_that);case ProfileNotFoundFailure() when notFound != null:
return notFound(_that);case ProfileInvalidUrlFailure() when invalidUrl != null:
return invalidUrl(_that);case ProfileInvalidConfigFailure() when invalidConfig != null:
return invalidConfig(_that);case ProfileDownloadFailure() when download != null:
return download(_that);case ProfileCancelByUserFailure() when cancelByUser != null:
return cancelByUser(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Object? error,  StackTrace? stackTrace)?  unexpected,TResult Function()?  notFound,TResult Function( String? message)?  invalidUrl,TResult Function( String? message,  ConfigOptionFailure? configOptionFailure,  ReceivedSubscription? received)?  invalidConfig,TResult Function( DownloadProblem problem,  int? statusCode,  String? detail)?  download,TResult Function( String? message)?  cancelByUser,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ProfileUnexpectedFailure() when unexpected != null:
return unexpected(_that.error,_that.stackTrace);case ProfileNotFoundFailure() when notFound != null:
return notFound();case ProfileInvalidUrlFailure() when invalidUrl != null:
return invalidUrl(_that.message);case ProfileInvalidConfigFailure() when invalidConfig != null:
return invalidConfig(_that.message,_that.configOptionFailure,_that.received);case ProfileDownloadFailure() when download != null:
return download(_that.problem,_that.statusCode,_that.detail);case ProfileCancelByUserFailure() when cancelByUser != null:
return cancelByUser(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Object? error,  StackTrace? stackTrace)  unexpected,required TResult Function()  notFound,required TResult Function( String? message)  invalidUrl,required TResult Function( String? message,  ConfigOptionFailure? configOptionFailure,  ReceivedSubscription? received)  invalidConfig,required TResult Function( DownloadProblem problem,  int? statusCode,  String? detail)  download,required TResult Function( String? message)  cancelByUser,}) {final _that = this;
switch (_that) {
case ProfileUnexpectedFailure():
return unexpected(_that.error,_that.stackTrace);case ProfileNotFoundFailure():
return notFound();case ProfileInvalidUrlFailure():
return invalidUrl(_that.message);case ProfileInvalidConfigFailure():
return invalidConfig(_that.message,_that.configOptionFailure,_that.received);case ProfileDownloadFailure():
return download(_that.problem,_that.statusCode,_that.detail);case ProfileCancelByUserFailure():
return cancelByUser(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Object? error,  StackTrace? stackTrace)?  unexpected,TResult? Function()?  notFound,TResult? Function( String? message)?  invalidUrl,TResult? Function( String? message,  ConfigOptionFailure? configOptionFailure,  ReceivedSubscription? received)?  invalidConfig,TResult? Function( DownloadProblem problem,  int? statusCode,  String? detail)?  download,TResult? Function( String? message)?  cancelByUser,}) {final _that = this;
switch (_that) {
case ProfileUnexpectedFailure() when unexpected != null:
return unexpected(_that.error,_that.stackTrace);case ProfileNotFoundFailure() when notFound != null:
return notFound();case ProfileInvalidUrlFailure() when invalidUrl != null:
return invalidUrl(_that.message);case ProfileInvalidConfigFailure() when invalidConfig != null:
return invalidConfig(_that.message,_that.configOptionFailure,_that.received);case ProfileDownloadFailure() when download != null:
return download(_that.problem,_that.statusCode,_that.detail);case ProfileCancelByUserFailure() when cancelByUser != null:
return cancelByUser(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ProfileUnexpectedFailure extends ProfileFailure with UnexpectedFailure {
  const ProfileUnexpectedFailure([this.error, this.stackTrace]): super._();
  

 final  Object? error;
 final  StackTrace? stackTrace;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileUnexpectedFailureCopyWith<ProfileUnexpectedFailure> get copyWith => _$ProfileUnexpectedFailureCopyWithImpl<ProfileUnexpectedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileUnexpectedFailure&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'ProfileFailure.unexpected(error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class $ProfileUnexpectedFailureCopyWith<$Res> implements $ProfileFailureCopyWith<$Res> {
  factory $ProfileUnexpectedFailureCopyWith(ProfileUnexpectedFailure value, $Res Function(ProfileUnexpectedFailure) _then) = _$ProfileUnexpectedFailureCopyWithImpl;
@useResult
$Res call({
 Object? error, StackTrace? stackTrace
});




}
/// @nodoc
class _$ProfileUnexpectedFailureCopyWithImpl<$Res>
    implements $ProfileUnexpectedFailureCopyWith<$Res> {
  _$ProfileUnexpectedFailureCopyWithImpl(this._self, this._then);

  final ProfileUnexpectedFailure _self;
  final $Res Function(ProfileUnexpectedFailure) _then;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(ProfileUnexpectedFailure(
freezed == error ? _self.error : error ,freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}


}

/// @nodoc


class ProfileNotFoundFailure extends ProfileFailure {
  const ProfileNotFoundFailure(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileNotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileFailure.notFound()';
}


}




/// @nodoc


class ProfileInvalidUrlFailure extends ProfileFailure with ExpectedFailure {
  const ProfileInvalidUrlFailure([this.message]): super._();
  

 final  String? message;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileInvalidUrlFailureCopyWith<ProfileInvalidUrlFailure> get copyWith => _$ProfileInvalidUrlFailureCopyWithImpl<ProfileInvalidUrlFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileInvalidUrlFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ProfileFailure.invalidUrl(message: $message)';
}


}

/// @nodoc
abstract mixin class $ProfileInvalidUrlFailureCopyWith<$Res> implements $ProfileFailureCopyWith<$Res> {
  factory $ProfileInvalidUrlFailureCopyWith(ProfileInvalidUrlFailure value, $Res Function(ProfileInvalidUrlFailure) _then) = _$ProfileInvalidUrlFailureCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$ProfileInvalidUrlFailureCopyWithImpl<$Res>
    implements $ProfileInvalidUrlFailureCopyWith<$Res> {
  _$ProfileInvalidUrlFailureCopyWithImpl(this._self, this._then);

  final ProfileInvalidUrlFailure _self;
  final $Res Function(ProfileInvalidUrlFailure) _then;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(ProfileInvalidUrlFailure(
freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ProfileInvalidConfigFailure extends ProfileFailure with ExpectedFailure {
  const ProfileInvalidConfigFailure([this.message, this.configOptionFailure, this.received]): super._();
  

 final  String? message;
 final  ConfigOptionFailure? configOptionFailure;
 final  ReceivedSubscription? received;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileInvalidConfigFailureCopyWith<ProfileInvalidConfigFailure> get copyWith => _$ProfileInvalidConfigFailureCopyWithImpl<ProfileInvalidConfigFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileInvalidConfigFailure&&(identical(other.message, message) || other.message == message)&&(identical(other.configOptionFailure, configOptionFailure) || other.configOptionFailure == configOptionFailure)&&(identical(other.received, received) || other.received == received));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,configOptionFailure,received);
}

@override
String toString() {
    return 'ProfileFailure.invalidConfig(message: $message, configOptionFailure: $configOptionFailure, received: $received)';
}


}

/// @nodoc
abstract mixin class $ProfileInvalidConfigFailureCopyWith<$Res> implements $ProfileFailureCopyWith<$Res> {
  factory $ProfileInvalidConfigFailureCopyWith(ProfileInvalidConfigFailure value, $Res Function(ProfileInvalidConfigFailure) _then) = _$ProfileInvalidConfigFailureCopyWithImpl;
@useResult
$Res call({
 String? message, ConfigOptionFailure? configOptionFailure, ReceivedSubscription? received
});


$ConfigOptionFailureCopyWith<$Res>? get configOptionFailure;

}
/// @nodoc
class _$ProfileInvalidConfigFailureCopyWithImpl<$Res>
    implements $ProfileInvalidConfigFailureCopyWith<$Res> {
  _$ProfileInvalidConfigFailureCopyWithImpl(this._self, this._then);

  final ProfileInvalidConfigFailure _self;
  final $Res Function(ProfileInvalidConfigFailure) _then;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? configOptionFailure = freezed,Object? received = freezed,}) {
  return _then(ProfileInvalidConfigFailure(
freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,freezed == configOptionFailure ? _self.configOptionFailure : configOptionFailure // ignore: cast_nullable_to_non_nullable
as ConfigOptionFailure?,freezed == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as ReceivedSubscription?,
  ));
}

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConfigOptionFailureCopyWith<$Res>? get configOptionFailure {
    if (_self.configOptionFailure == null) {
    return null;
  }

  return $ConfigOptionFailureCopyWith<$Res>(_self.configOptionFailure!, (value) {
    return _then(_self.copyWith(configOptionFailure: value));
  });
}
}

/// @nodoc


class ProfileDownloadFailure extends ProfileFailure with ExpectedFailure {
  const ProfileDownloadFailure(this.problem, {this.statusCode, this.detail}): super._();
  

 final  DownloadProblem problem;
 final  int? statusCode;
 final  String? detail;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileDownloadFailureCopyWith<ProfileDownloadFailure> get copyWith => _$ProfileDownloadFailureCopyWithImpl<ProfileDownloadFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileDownloadFailure&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,problem,statusCode,detail);
}

@override
String toString() {
    return 'ProfileFailure.download(problem: $problem, statusCode: $statusCode, detail: $detail)';
}


}

/// @nodoc
abstract mixin class $ProfileDownloadFailureCopyWith<$Res> implements $ProfileFailureCopyWith<$Res> {
  factory $ProfileDownloadFailureCopyWith(ProfileDownloadFailure value, $Res Function(ProfileDownloadFailure) _then) = _$ProfileDownloadFailureCopyWithImpl;
@useResult
$Res call({
 DownloadProblem problem, int? statusCode, String? detail
});




}
/// @nodoc
class _$ProfileDownloadFailureCopyWithImpl<$Res>
    implements $ProfileDownloadFailureCopyWith<$Res> {
  _$ProfileDownloadFailureCopyWithImpl(this._self, this._then);

  final ProfileDownloadFailure _self;
  final $Res Function(ProfileDownloadFailure) _then;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? problem = null,Object? statusCode = freezed,Object? detail = freezed,}) {
  return _then(ProfileDownloadFailure(
null == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as DownloadProblem,statusCode: freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ProfileCancelByUserFailure extends ProfileFailure with ExpectedFailure {
  const ProfileCancelByUserFailure([this.message]): super._();
  

 final  String? message;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCancelByUserFailureCopyWith<ProfileCancelByUserFailure> get copyWith => _$ProfileCancelByUserFailureCopyWithImpl<ProfileCancelByUserFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileCancelByUserFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ProfileFailure.cancelByUser(message: $message)';
}


}

/// @nodoc
abstract mixin class $ProfileCancelByUserFailureCopyWith<$Res> implements $ProfileFailureCopyWith<$Res> {
  factory $ProfileCancelByUserFailureCopyWith(ProfileCancelByUserFailure value, $Res Function(ProfileCancelByUserFailure) _then) = _$ProfileCancelByUserFailureCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$ProfileCancelByUserFailureCopyWithImpl<$Res>
    implements $ProfileCancelByUserFailureCopyWith<$Res> {
  _$ProfileCancelByUserFailureCopyWithImpl(this._self, this._then);

  final ProfileCancelByUserFailure _self;
  final $Res Function(ProfileCancelByUserFailure) _then;

/// Create a copy of ProfileFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(ProfileCancelByUserFailure(
freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
