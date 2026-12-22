// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileDetailsState {

 AsyncValue<void> get loadingState; ProfileEntity get profile; AsyncValue<EditableConfig> get config; bool get isDetailsChanged;
/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileDetailsStateCopyWith<ProfileDetailsState> get copyWith => _$ProfileDetailsStateCopyWithImpl<ProfileDetailsState>(this as ProfileDetailsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileDetailsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileDetailsState&&(identical(other.loadingState, _this.loadingState) || other.loadingState == _this.loadingState)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.config, _this.config) || other.config == _this.config)&&(identical(other.isDetailsChanged, _this.isDetailsChanged) || other.isDetailsChanged == _this.isDetailsChanged));
}


@override
int get hashCode {
  final _this = this as ProfileDetailsState;
  return Object.hash(runtimeType,_this.loadingState,_this.profile,_this.config,_this.isDetailsChanged);
}

@override
String toString() {
  final _this = this as ProfileDetailsState;
  return 'ProfileDetailsState(loadingState: ${_this.loadingState}, profile: ${_this.profile}, config: ${_this.config}, isDetailsChanged: ${_this.isDetailsChanged})';
}


}

/// @nodoc
abstract mixin class $ProfileDetailsStateCopyWith<$Res>  {
  factory $ProfileDetailsStateCopyWith(ProfileDetailsState value, $Res Function(ProfileDetailsState) _then) = _$ProfileDetailsStateCopyWithImpl;
@useResult
$Res call({
 AsyncValue<void> loadingState, ProfileEntity profile, AsyncValue<EditableConfig> config, bool isDetailsChanged
});


$ProfileEntityCopyWith<$Res> get profile;

}
/// @nodoc
class _$ProfileDetailsStateCopyWithImpl<$Res>
    implements $ProfileDetailsStateCopyWith<$Res> {
  _$ProfileDetailsStateCopyWithImpl(this._self, this._then);

  final ProfileDetailsState _self;
  final $Res Function(ProfileDetailsState) _then;

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loadingState = null,Object? profile = null,Object? config = null,Object? isDetailsChanged = null,}) {
  return _then(ProfileDetailsState(
loadingState: null == loadingState ? _self.loadingState : loadingState // ignore: cast_nullable_to_non_nullable
as AsyncValue<void>,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ProfileEntity,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AsyncValue<EditableConfig>,isDetailsChanged: null == isDetailsChanged ? _self.isDetailsChanged : isDetailsChanged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileEntityCopyWith<$Res> get profile {
  
  return $ProfileEntityCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileDetailsState].
extension ProfileDetailsStatePatterns on ProfileDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileDetailsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileDetailsState value)  $default,){
final _that = this;
switch (_that) {
case _ProfileDetailsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileDetailsState value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AsyncValue<void> loadingState,  ProfileEntity profile,  AsyncValue<EditableConfig> config,  bool isDetailsChanged)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
return $default(_that.loadingState,_that.profile,_that.config,_that.isDetailsChanged);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AsyncValue<void> loadingState,  ProfileEntity profile,  AsyncValue<EditableConfig> config,  bool isDetailsChanged)  $default,) {final _that = this;
switch (_that) {
case _ProfileDetailsState():
return $default(_that.loadingState,_that.profile,_that.config,_that.isDetailsChanged);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AsyncValue<void> loadingState,  ProfileEntity profile,  AsyncValue<EditableConfig> config,  bool isDetailsChanged)?  $default,) {final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
return $default(_that.loadingState,_that.profile,_that.config,_that.isDetailsChanged);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileDetailsState extends ProfileDetailsState {
  const _ProfileDetailsState({required this.loadingState, required this.profile, required this.config, required this.isDetailsChanged}): super._();
  

@override final  AsyncValue<void> loadingState;
@override final  ProfileEntity profile;
@override final  AsyncValue<EditableConfig> config;
@override final  bool isDetailsChanged;

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileDetailsStateCopyWith<_ProfileDetailsState> get copyWith => __$ProfileDetailsStateCopyWithImpl<_ProfileDetailsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileDetailsState&&(identical(other.loadingState, loadingState) || other.loadingState == loadingState)&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.config, config) || other.config == config)&&(identical(other.isDetailsChanged, isDetailsChanged) || other.isDetailsChanged == isDetailsChanged));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loadingState,profile,config,isDetailsChanged);
}

@override
String toString() {
    return 'ProfileDetailsState(loadingState: $loadingState, profile: $profile, config: $config, isDetailsChanged: $isDetailsChanged)';
}


}

/// @nodoc
abstract mixin class _$ProfileDetailsStateCopyWith<$Res> implements $ProfileDetailsStateCopyWith<$Res> {
  factory _$ProfileDetailsStateCopyWith(_ProfileDetailsState value, $Res Function(_ProfileDetailsState) _then) = __$ProfileDetailsStateCopyWithImpl;
@override @useResult
$Res call({
 AsyncValue<void> loadingState, ProfileEntity profile, AsyncValue<EditableConfig> config, bool isDetailsChanged
});


@override $ProfileEntityCopyWith<$Res> get profile;

}
/// @nodoc
class __$ProfileDetailsStateCopyWithImpl<$Res>
    implements _$ProfileDetailsStateCopyWith<$Res> {
  __$ProfileDetailsStateCopyWithImpl(this._self, this._then);

  final _ProfileDetailsState _self;
  final $Res Function(_ProfileDetailsState) _then;

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loadingState = null,Object? profile = null,Object? config = null,Object? isDetailsChanged = null,}) {
  return _then(_ProfileDetailsState(
loadingState: null == loadingState ? _self.loadingState : loadingState // ignore: cast_nullable_to_non_nullable
as AsyncValue<void>,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as ProfileEntity,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AsyncValue<EditableConfig>,isDetailsChanged: null == isDetailsChanged ? _self.isDetailsChanged : isDetailsChanged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileEntityCopyWith<$Res> get profile {
  
  return $ProfileEntityCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
