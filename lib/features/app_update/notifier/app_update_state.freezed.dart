// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_update_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppUpdateState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateState()';
}


}

/// @nodoc
class $AppUpdateStateCopyWith<$Res>  {
$AppUpdateStateCopyWith(AppUpdateState _, $Res Function(AppUpdateState) __);
}


/// Adds pattern-matching-related methods to [AppUpdateState].
extension AppUpdateStatePatterns on AppUpdateState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AppUpdateStateInitial value)?  initial,TResult Function( AppUpdateStateDisabled value)?  disabled,TResult Function( AppUpdateStateChecking value)?  checking,TResult Function( AppUpdateStateError value)?  error,TResult Function( AppUpdateStateAvailable value)?  available,TResult Function( AppUpdateStateIgnored value)?  ignored,TResult Function( AppUpdateStateNotAvailable value)?  notAvailable,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AppUpdateStateInitial() when initial != null:
return initial(_that);case AppUpdateStateDisabled() when disabled != null:
return disabled(_that);case AppUpdateStateChecking() when checking != null:
return checking(_that);case AppUpdateStateError() when error != null:
return error(_that);case AppUpdateStateAvailable() when available != null:
return available(_that);case AppUpdateStateIgnored() when ignored != null:
return ignored(_that);case AppUpdateStateNotAvailable() when notAvailable != null:
return notAvailable(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AppUpdateStateInitial value)  initial,required TResult Function( AppUpdateStateDisabled value)  disabled,required TResult Function( AppUpdateStateChecking value)  checking,required TResult Function( AppUpdateStateError value)  error,required TResult Function( AppUpdateStateAvailable value)  available,required TResult Function( AppUpdateStateIgnored value)  ignored,required TResult Function( AppUpdateStateNotAvailable value)  notAvailable,}){
final _that = this;
switch (_that) {
case AppUpdateStateInitial():
return initial(_that);case AppUpdateStateDisabled():
return disabled(_that);case AppUpdateStateChecking():
return checking(_that);case AppUpdateStateError():
return error(_that);case AppUpdateStateAvailable():
return available(_that);case AppUpdateStateIgnored():
return ignored(_that);case AppUpdateStateNotAvailable():
return notAvailable(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AppUpdateStateInitial value)?  initial,TResult? Function( AppUpdateStateDisabled value)?  disabled,TResult? Function( AppUpdateStateChecking value)?  checking,TResult? Function( AppUpdateStateError value)?  error,TResult? Function( AppUpdateStateAvailable value)?  available,TResult? Function( AppUpdateStateIgnored value)?  ignored,TResult? Function( AppUpdateStateNotAvailable value)?  notAvailable,}){
final _that = this;
switch (_that) {
case AppUpdateStateInitial() when initial != null:
return initial(_that);case AppUpdateStateDisabled() when disabled != null:
return disabled(_that);case AppUpdateStateChecking() when checking != null:
return checking(_that);case AppUpdateStateError() when error != null:
return error(_that);case AppUpdateStateAvailable() when available != null:
return available(_that);case AppUpdateStateIgnored() when ignored != null:
return ignored(_that);case AppUpdateStateNotAvailable() when notAvailable != null:
return notAvailable(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  disabled,TResult Function()?  checking,TResult Function( AppUpdateFailure error)?  error,TResult Function( RemoteVersionEntity versionInfo)?  available,TResult Function( RemoteVersionEntity versionInfo)?  ignored,TResult Function()?  notAvailable,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AppUpdateStateInitial() when initial != null:
return initial();case AppUpdateStateDisabled() when disabled != null:
return disabled();case AppUpdateStateChecking() when checking != null:
return checking();case AppUpdateStateError() when error != null:
return error(_that.error);case AppUpdateStateAvailable() when available != null:
return available(_that.versionInfo);case AppUpdateStateIgnored() when ignored != null:
return ignored(_that.versionInfo);case AppUpdateStateNotAvailable() when notAvailable != null:
return notAvailable();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  disabled,required TResult Function()  checking,required TResult Function( AppUpdateFailure error)  error,required TResult Function( RemoteVersionEntity versionInfo)  available,required TResult Function( RemoteVersionEntity versionInfo)  ignored,required TResult Function()  notAvailable,}) {final _that = this;
switch (_that) {
case AppUpdateStateInitial():
return initial();case AppUpdateStateDisabled():
return disabled();case AppUpdateStateChecking():
return checking();case AppUpdateStateError():
return error(_that.error);case AppUpdateStateAvailable():
return available(_that.versionInfo);case AppUpdateStateIgnored():
return ignored(_that.versionInfo);case AppUpdateStateNotAvailable():
return notAvailable();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  disabled,TResult? Function()?  checking,TResult? Function( AppUpdateFailure error)?  error,TResult? Function( RemoteVersionEntity versionInfo)?  available,TResult? Function( RemoteVersionEntity versionInfo)?  ignored,TResult? Function()?  notAvailable,}) {final _that = this;
switch (_that) {
case AppUpdateStateInitial() when initial != null:
return initial();case AppUpdateStateDisabled() when disabled != null:
return disabled();case AppUpdateStateChecking() when checking != null:
return checking();case AppUpdateStateError() when error != null:
return error(_that.error);case AppUpdateStateAvailable() when available != null:
return available(_that.versionInfo);case AppUpdateStateIgnored() when ignored != null:
return ignored(_that.versionInfo);case AppUpdateStateNotAvailable() when notAvailable != null:
return notAvailable();case _:
  return null;

}
}

}

/// @nodoc


class AppUpdateStateInitial implements AppUpdateState {
  const AppUpdateStateInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateState.initial()';
}


}




/// @nodoc


class AppUpdateStateDisabled implements AppUpdateState {
  const AppUpdateStateDisabled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateDisabled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateState.disabled()';
}


}




/// @nodoc


class AppUpdateStateChecking implements AppUpdateState {
  const AppUpdateStateChecking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateChecking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateState.checking()';
}


}




/// @nodoc


class AppUpdateStateError implements AppUpdateState {
  const AppUpdateStateError(this.error);
  

 final  AppUpdateFailure error;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateStateErrorCopyWith<AppUpdateStateError> get copyWith => _$AppUpdateStateErrorCopyWithImpl<AppUpdateStateError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateError&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,error);
}

@override
String toString() {
    return 'AppUpdateState.error(error: $error)';
}


}

/// @nodoc
abstract mixin class $AppUpdateStateErrorCopyWith<$Res> implements $AppUpdateStateCopyWith<$Res> {
  factory $AppUpdateStateErrorCopyWith(AppUpdateStateError value, $Res Function(AppUpdateStateError) _then) = _$AppUpdateStateErrorCopyWithImpl;
@useResult
$Res call({
 AppUpdateFailure error
});




}
/// @nodoc
class _$AppUpdateStateErrorCopyWithImpl<$Res>
    implements $AppUpdateStateErrorCopyWith<$Res> {
  _$AppUpdateStateErrorCopyWithImpl(this._self, this._then);

  final AppUpdateStateError _self;
  final $Res Function(AppUpdateStateError) _then;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(AppUpdateStateError(
null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppUpdateFailure,
  ));
}


}

/// @nodoc


class AppUpdateStateAvailable implements AppUpdateState {
  const AppUpdateStateAvailable(this.versionInfo);
  

 final  RemoteVersionEntity versionInfo;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateStateAvailableCopyWith<AppUpdateStateAvailable> get copyWith => _$AppUpdateStateAvailableCopyWithImpl<AppUpdateStateAvailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateAvailable&&(identical(other.versionInfo, versionInfo) || other.versionInfo == versionInfo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,versionInfo);
}

@override
String toString() {
    return 'AppUpdateState.available(versionInfo: $versionInfo)';
}


}

/// @nodoc
abstract mixin class $AppUpdateStateAvailableCopyWith<$Res> implements $AppUpdateStateCopyWith<$Res> {
  factory $AppUpdateStateAvailableCopyWith(AppUpdateStateAvailable value, $Res Function(AppUpdateStateAvailable) _then) = _$AppUpdateStateAvailableCopyWithImpl;
@useResult
$Res call({
 RemoteVersionEntity versionInfo
});


$RemoteVersionEntityCopyWith<$Res> get versionInfo;

}
/// @nodoc
class _$AppUpdateStateAvailableCopyWithImpl<$Res>
    implements $AppUpdateStateAvailableCopyWith<$Res> {
  _$AppUpdateStateAvailableCopyWithImpl(this._self, this._then);

  final AppUpdateStateAvailable _self;
  final $Res Function(AppUpdateStateAvailable) _then;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? versionInfo = null,}) {
  return _then(AppUpdateStateAvailable(
null == versionInfo ? _self.versionInfo : versionInfo // ignore: cast_nullable_to_non_nullable
as RemoteVersionEntity,
  ));
}

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RemoteVersionEntityCopyWith<$Res> get versionInfo {
  
  return $RemoteVersionEntityCopyWith<$Res>(_self.versionInfo, (value) {
    return _then(_self.copyWith(versionInfo: value));
  });
}
}

/// @nodoc


class AppUpdateStateIgnored implements AppUpdateState {
  const AppUpdateStateIgnored(this.versionInfo);
  

 final  RemoteVersionEntity versionInfo;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUpdateStateIgnoredCopyWith<AppUpdateStateIgnored> get copyWith => _$AppUpdateStateIgnoredCopyWithImpl<AppUpdateStateIgnored>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateIgnored&&(identical(other.versionInfo, versionInfo) || other.versionInfo == versionInfo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,versionInfo);
}

@override
String toString() {
    return 'AppUpdateState.ignored(versionInfo: $versionInfo)';
}


}

/// @nodoc
abstract mixin class $AppUpdateStateIgnoredCopyWith<$Res> implements $AppUpdateStateCopyWith<$Res> {
  factory $AppUpdateStateIgnoredCopyWith(AppUpdateStateIgnored value, $Res Function(AppUpdateStateIgnored) _then) = _$AppUpdateStateIgnoredCopyWithImpl;
@useResult
$Res call({
 RemoteVersionEntity versionInfo
});


$RemoteVersionEntityCopyWith<$Res> get versionInfo;

}
/// @nodoc
class _$AppUpdateStateIgnoredCopyWithImpl<$Res>
    implements $AppUpdateStateIgnoredCopyWith<$Res> {
  _$AppUpdateStateIgnoredCopyWithImpl(this._self, this._then);

  final AppUpdateStateIgnored _self;
  final $Res Function(AppUpdateStateIgnored) _then;

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? versionInfo = null,}) {
  return _then(AppUpdateStateIgnored(
null == versionInfo ? _self.versionInfo : versionInfo // ignore: cast_nullable_to_non_nullable
as RemoteVersionEntity,
  ));
}

/// Create a copy of AppUpdateState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RemoteVersionEntityCopyWith<$Res> get versionInfo {
  
  return $RemoteVersionEntityCopyWith<$Res>(_self.versionInfo, (value) {
    return _then(_self.copyWith(versionInfo: value));
  });
}
}

/// @nodoc


class AppUpdateStateNotAvailable implements AppUpdateState {
  const AppUpdateStateNotAvailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUpdateStateNotAvailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppUpdateState.notAvailable()';
}


}




// dart format on
