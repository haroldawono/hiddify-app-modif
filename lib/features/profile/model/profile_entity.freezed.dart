// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileEntity {

 String get id; bool get active; String get name; DateTime get lastUpdate; Map<String, dynamic>? get populatedHeaders; UserOverride? get userOverride; bool get pinned;
/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileEntityCopyWith<ProfileEntity> get copyWith => _$ProfileEntityCopyWithImpl<ProfileEntity>(this as ProfileEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lastUpdate, _this.lastUpdate) || other.lastUpdate == _this.lastUpdate)&&const DeepCollectionEquality().equals(other.populatedHeaders, _this.populatedHeaders)&&(identical(other.userOverride, _this.userOverride) || other.userOverride == _this.userOverride)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned));
}


@override
int get hashCode {
  final _this = this as ProfileEntity;
  return Object.hash(runtimeType,_this.id,_this.active,_this.name,_this.lastUpdate,const DeepCollectionEquality().hash(_this.populatedHeaders),_this.userOverride,_this.pinned);
}

@override
String toString() {
  final _this = this as ProfileEntity;
  return 'ProfileEntity(id: ${_this.id}, active: ${_this.active}, name: ${_this.name}, lastUpdate: ${_this.lastUpdate}, populatedHeaders: ${_this.populatedHeaders}, userOverride: ${_this.userOverride}, pinned: ${_this.pinned})';
}


}

/// @nodoc
abstract mixin class $ProfileEntityCopyWith<$Res>  {
  factory $ProfileEntityCopyWith(ProfileEntity value, $Res Function(ProfileEntity) _then) = _$ProfileEntityCopyWithImpl;
@useResult
$Res call({
 String id, bool active, String name, DateTime lastUpdate, Map<String, dynamic>? populatedHeaders, UserOverride? userOverride, bool pinned
});


$UserOverrideCopyWith<$Res>? get userOverride;

}
/// @nodoc
class _$ProfileEntityCopyWithImpl<$Res>
    implements $ProfileEntityCopyWith<$Res> {
  _$ProfileEntityCopyWithImpl(this._self, this._then);

  final ProfileEntity _self;
  final $Res Function(ProfileEntity) _then;

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? active = null,Object? name = null,Object? lastUpdate = null,Object? populatedHeaders = freezed,Object? userOverride = freezed,Object? pinned = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lastUpdate: null == lastUpdate ? _self.lastUpdate : lastUpdate // ignore: cast_nullable_to_non_nullable
as DateTime,populatedHeaders: freezed == populatedHeaders ? _self.populatedHeaders : populatedHeaders // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,userOverride: freezed == userOverride ? _self.userOverride : userOverride // ignore: cast_nullable_to_non_nullable
as UserOverride?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserOverrideCopyWith<$Res>? get userOverride {
    if (_self.userOverride == null) {
    return null;
  }

  return $UserOverrideCopyWith<$Res>(_self.userOverride!, (value) {
    return _then(_self.copyWith(userOverride: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileEntity].
extension ProfileEntityPatterns on ProfileEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteProfileEntity value)?  remote,TResult Function( LocalProfileEntity value)?  local,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteProfileEntity() when remote != null:
return remote(_that);case LocalProfileEntity() when local != null:
return local(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteProfileEntity value)  remote,required TResult Function( LocalProfileEntity value)  local,}){
final _that = this;
switch (_that) {
case RemoteProfileEntity():
return remote(_that);case LocalProfileEntity():
return local(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteProfileEntity value)?  remote,TResult? Function( LocalProfileEntity value)?  local,}){
final _that = this;
switch (_that) {
case RemoteProfileEntity() when remote != null:
return remote(_that);case LocalProfileEntity() when local != null:
return local(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  bool active,  String name,  String url,  DateTime lastUpdate,  ProfileOptions? options,  SubscriptionInfo? subInfo,  String? webPageUrl,  String? supportUrl,  Map<String, dynamic>? populatedHeaders,  UserOverride? userOverride,  bool pinned)?  remote,TResult Function( String id,  bool active,  String name,  DateTime lastUpdate,  Map<String, dynamic>? populatedHeaders,  UserOverride? userOverride,  bool pinned)?  local,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteProfileEntity() when remote != null:
return remote(_that.id,_that.active,_that.name,_that.url,_that.lastUpdate,_that.options,_that.subInfo,_that.webPageUrl,_that.supportUrl,_that.populatedHeaders,_that.userOverride,_that.pinned);case LocalProfileEntity() when local != null:
return local(_that.id,_that.active,_that.name,_that.lastUpdate,_that.populatedHeaders,_that.userOverride,_that.pinned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  bool active,  String name,  String url,  DateTime lastUpdate,  ProfileOptions? options,  SubscriptionInfo? subInfo,  String? webPageUrl,  String? supportUrl,  Map<String, dynamic>? populatedHeaders,  UserOverride? userOverride,  bool pinned)  remote,required TResult Function( String id,  bool active,  String name,  DateTime lastUpdate,  Map<String, dynamic>? populatedHeaders,  UserOverride? userOverride,  bool pinned)  local,}) {final _that = this;
switch (_that) {
case RemoteProfileEntity():
return remote(_that.id,_that.active,_that.name,_that.url,_that.lastUpdate,_that.options,_that.subInfo,_that.webPageUrl,_that.supportUrl,_that.populatedHeaders,_that.userOverride,_that.pinned);case LocalProfileEntity():
return local(_that.id,_that.active,_that.name,_that.lastUpdate,_that.populatedHeaders,_that.userOverride,_that.pinned);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  bool active,  String name,  String url,  DateTime lastUpdate,  ProfileOptions? options,  SubscriptionInfo? subInfo,  String? webPageUrl,  String? supportUrl,  Map<String, dynamic>? populatedHeaders,  UserOverride? userOverride,  bool pinned)?  remote,TResult? Function( String id,  bool active,  String name,  DateTime lastUpdate,  Map<String, dynamic>? populatedHeaders,  UserOverride? userOverride,  bool pinned)?  local,}) {final _that = this;
switch (_that) {
case RemoteProfileEntity() when remote != null:
return remote(_that.id,_that.active,_that.name,_that.url,_that.lastUpdate,_that.options,_that.subInfo,_that.webPageUrl,_that.supportUrl,_that.populatedHeaders,_that.userOverride,_that.pinned);case LocalProfileEntity() when local != null:
return local(_that.id,_that.active,_that.name,_that.lastUpdate,_that.populatedHeaders,_that.userOverride,_that.pinned);case _:
  return null;

}
}

}

/// @nodoc


class RemoteProfileEntity extends ProfileEntity {
  const RemoteProfileEntity({required this.id, required this.active, required this.name, required this.url, required this.lastUpdate, this.options, this.subInfo, this.webPageUrl, this.supportUrl,  Map<String, dynamic>? populatedHeaders, this.userOverride, this.pinned = false}): _populatedHeaders = populatedHeaders,super._();
  

@override final  String id;
@override final  bool active;
@override final  String name;
 final  String url;
@override final  DateTime lastUpdate;
 final  ProfileOptions? options;
 final  SubscriptionInfo? subInfo;
 final  String? webPageUrl;
 final  String? supportUrl;
 final  Map<String, dynamic>? _populatedHeaders;
@override Map<String, dynamic>? get populatedHeaders {
  final value = _populatedHeaders;
  if (value == null) return null;
  if (_populatedHeaders is EqualUnmodifiableMapView) return _populatedHeaders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  UserOverride? userOverride;
@override@JsonKey() final  bool pinned;

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteProfileEntityCopyWith<RemoteProfileEntity> get copyWith => _$RemoteProfileEntityCopyWithImpl<RemoteProfileEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteProfileEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.active, active) || other.active == active)&&(identical(other.name, name) || other.name == name)&&(identical(other.url, url) || other.url == url)&&(identical(other.lastUpdate, lastUpdate) || other.lastUpdate == lastUpdate)&&(identical(other.options, options) || other.options == options)&&(identical(other.subInfo, subInfo) || other.subInfo == subInfo)&&(identical(other.webPageUrl, webPageUrl) || other.webPageUrl == webPageUrl)&&(identical(other.supportUrl, supportUrl) || other.supportUrl == supportUrl)&&const DeepCollectionEquality().equals(other.populatedHeaders, _populatedHeaders)&&(identical(other.userOverride, userOverride) || other.userOverride == userOverride)&&(identical(other.pinned, pinned) || other.pinned == pinned));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,active,name,url,lastUpdate,options,subInfo,webPageUrl,supportUrl,const DeepCollectionEquality().hash(_populatedHeaders),userOverride,pinned);
}

@override
String toString() {
    return 'ProfileEntity.remote(id: $id, active: $active, name: $name, url: $url, lastUpdate: $lastUpdate, options: $options, subInfo: $subInfo, webPageUrl: $webPageUrl, supportUrl: $supportUrl, populatedHeaders: $populatedHeaders, userOverride: $userOverride, pinned: $pinned)';
}


}

/// @nodoc
abstract mixin class $RemoteProfileEntityCopyWith<$Res> implements $ProfileEntityCopyWith<$Res> {
  factory $RemoteProfileEntityCopyWith(RemoteProfileEntity value, $Res Function(RemoteProfileEntity) _then) = _$RemoteProfileEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, bool active, String name, String url, DateTime lastUpdate, ProfileOptions? options, SubscriptionInfo? subInfo, String? webPageUrl, String? supportUrl, Map<String, dynamic>? populatedHeaders, UserOverride? userOverride, bool pinned
});


$ProfileOptionsCopyWith<$Res>? get options;$SubscriptionInfoCopyWith<$Res>? get subInfo;@override $UserOverrideCopyWith<$Res>? get userOverride;

}
/// @nodoc
class _$RemoteProfileEntityCopyWithImpl<$Res>
    implements $RemoteProfileEntityCopyWith<$Res> {
  _$RemoteProfileEntityCopyWithImpl(this._self, this._then);

  final RemoteProfileEntity _self;
  final $Res Function(RemoteProfileEntity) _then;

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? active = null,Object? name = null,Object? url = null,Object? lastUpdate = null,Object? options = freezed,Object? subInfo = freezed,Object? webPageUrl = freezed,Object? supportUrl = freezed,Object? populatedHeaders = freezed,Object? userOverride = freezed,Object? pinned = null,}) {
  return _then(RemoteProfileEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,lastUpdate: null == lastUpdate ? _self.lastUpdate : lastUpdate // ignore: cast_nullable_to_non_nullable
as DateTime,options: freezed == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as ProfileOptions?,subInfo: freezed == subInfo ? _self.subInfo : subInfo // ignore: cast_nullable_to_non_nullable
as SubscriptionInfo?,webPageUrl: freezed == webPageUrl ? _self.webPageUrl : webPageUrl // ignore: cast_nullable_to_non_nullable
as String?,supportUrl: freezed == supportUrl ? _self.supportUrl : supportUrl // ignore: cast_nullable_to_non_nullable
as String?,populatedHeaders: freezed == populatedHeaders ? _self._populatedHeaders : populatedHeaders // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,userOverride: freezed == userOverride ? _self.userOverride : userOverride // ignore: cast_nullable_to_non_nullable
as UserOverride?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileOptionsCopyWith<$Res>? get options {
    if (_self.options == null) {
    return null;
  }

  return $ProfileOptionsCopyWith<$Res>(_self.options!, (value) {
    return _then(_self.copyWith(options: value));
  });
}/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionInfoCopyWith<$Res>? get subInfo {
    if (_self.subInfo == null) {
    return null;
  }

  return $SubscriptionInfoCopyWith<$Res>(_self.subInfo!, (value) {
    return _then(_self.copyWith(subInfo: value));
  });
}/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserOverrideCopyWith<$Res>? get userOverride {
    if (_self.userOverride == null) {
    return null;
  }

  return $UserOverrideCopyWith<$Res>(_self.userOverride!, (value) {
    return _then(_self.copyWith(userOverride: value));
  });
}
}

/// @nodoc


class LocalProfileEntity extends ProfileEntity {
  const LocalProfileEntity({required this.id, required this.active, required this.name, required this.lastUpdate,  Map<String, dynamic>? populatedHeaders, this.userOverride, this.pinned = false}): _populatedHeaders = populatedHeaders,super._();
  

@override final  String id;
@override final  bool active;
@override final  String name;
@override final  DateTime lastUpdate;
 final  Map<String, dynamic>? _populatedHeaders;
@override Map<String, dynamic>? get populatedHeaders {
  final value = _populatedHeaders;
  if (value == null) return null;
  if (_populatedHeaders is EqualUnmodifiableMapView) return _populatedHeaders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  UserOverride? userOverride;
@override@JsonKey() final  bool pinned;

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocalProfileEntityCopyWith<LocalProfileEntity> get copyWith => _$LocalProfileEntityCopyWithImpl<LocalProfileEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LocalProfileEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.active, active) || other.active == active)&&(identical(other.name, name) || other.name == name)&&(identical(other.lastUpdate, lastUpdate) || other.lastUpdate == lastUpdate)&&const DeepCollectionEquality().equals(other.populatedHeaders, _populatedHeaders)&&(identical(other.userOverride, userOverride) || other.userOverride == userOverride)&&(identical(other.pinned, pinned) || other.pinned == pinned));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,active,name,lastUpdate,const DeepCollectionEquality().hash(_populatedHeaders),userOverride,pinned);
}

@override
String toString() {
    return 'ProfileEntity.local(id: $id, active: $active, name: $name, lastUpdate: $lastUpdate, populatedHeaders: $populatedHeaders, userOverride: $userOverride, pinned: $pinned)';
}


}

/// @nodoc
abstract mixin class $LocalProfileEntityCopyWith<$Res> implements $ProfileEntityCopyWith<$Res> {
  factory $LocalProfileEntityCopyWith(LocalProfileEntity value, $Res Function(LocalProfileEntity) _then) = _$LocalProfileEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, bool active, String name, DateTime lastUpdate, Map<String, dynamic>? populatedHeaders, UserOverride? userOverride, bool pinned
});


@override $UserOverrideCopyWith<$Res>? get userOverride;

}
/// @nodoc
class _$LocalProfileEntityCopyWithImpl<$Res>
    implements $LocalProfileEntityCopyWith<$Res> {
  _$LocalProfileEntityCopyWithImpl(this._self, this._then);

  final LocalProfileEntity _self;
  final $Res Function(LocalProfileEntity) _then;

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? active = null,Object? name = null,Object? lastUpdate = null,Object? populatedHeaders = freezed,Object? userOverride = freezed,Object? pinned = null,}) {
  return _then(LocalProfileEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lastUpdate: null == lastUpdate ? _self.lastUpdate : lastUpdate // ignore: cast_nullable_to_non_nullable
as DateTime,populatedHeaders: freezed == populatedHeaders ? _self._populatedHeaders : populatedHeaders // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,userOverride: freezed == userOverride ? _self.userOverride : userOverride // ignore: cast_nullable_to_non_nullable
as UserOverride?,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProfileEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserOverrideCopyWith<$Res>? get userOverride {
    if (_self.userOverride == null) {
    return null;
  }

  return $UserOverrideCopyWith<$Res>(_self.userOverride!, (value) {
    return _then(_self.copyWith(userOverride: value));
  });
}
}

/// @nodoc
mixin _$ProfileOptions {

 Duration get updateInterval;
/// Create a copy of ProfileOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileOptionsCopyWith<ProfileOptions> get copyWith => _$ProfileOptionsCopyWithImpl<ProfileOptions>(this as ProfileOptions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileOptions&&(identical(other.updateInterval, _this.updateInterval) || other.updateInterval == _this.updateInterval));
}


@override
int get hashCode {
  final _this = this as ProfileOptions;
  return Object.hash(runtimeType,_this.updateInterval);
}

@override
String toString() {
  final _this = this as ProfileOptions;
  return 'ProfileOptions(updateInterval: ${_this.updateInterval})';
}


}

/// @nodoc
abstract mixin class $ProfileOptionsCopyWith<$Res>  {
  factory $ProfileOptionsCopyWith(ProfileOptions value, $Res Function(ProfileOptions) _then) = _$ProfileOptionsCopyWithImpl;
@useResult
$Res call({
 Duration updateInterval
});




}
/// @nodoc
class _$ProfileOptionsCopyWithImpl<$Res>
    implements $ProfileOptionsCopyWith<$Res> {
  _$ProfileOptionsCopyWithImpl(this._self, this._then);

  final ProfileOptions _self;
  final $Res Function(ProfileOptions) _then;

/// Create a copy of ProfileOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? updateInterval = null,}) {
  return _then(ProfileOptions(
updateInterval: null == updateInterval ? _self.updateInterval : updateInterval // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileOptions].
extension ProfileOptionsPatterns on ProfileOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileOptions value)  $default,){
final _that = this;
switch (_that) {
case _ProfileOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileOptions value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration updateInterval)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileOptions() when $default != null:
return $default(_that.updateInterval);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration updateInterval)  $default,) {final _that = this;
switch (_that) {
case _ProfileOptions():
return $default(_that.updateInterval);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration updateInterval)?  $default,) {final _that = this;
switch (_that) {
case _ProfileOptions() when $default != null:
return $default(_that.updateInterval);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileOptions implements ProfileOptions {
  const _ProfileOptions({this.updateInterval = Duration.zero});
  

@override@JsonKey() final  Duration updateInterval;

/// Create a copy of ProfileOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileOptionsCopyWith<_ProfileOptions> get copyWith => __$ProfileOptionsCopyWithImpl<_ProfileOptions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileOptions&&(identical(other.updateInterval, updateInterval) || other.updateInterval == updateInterval));
}


@override
int get hashCode {
    return Object.hash(runtimeType,updateInterval);
}

@override
String toString() {
    return 'ProfileOptions(updateInterval: $updateInterval)';
}


}

/// @nodoc
abstract mixin class _$ProfileOptionsCopyWith<$Res> implements $ProfileOptionsCopyWith<$Res> {
  factory _$ProfileOptionsCopyWith(_ProfileOptions value, $Res Function(_ProfileOptions) _then) = __$ProfileOptionsCopyWithImpl;
@override @useResult
$Res call({
 Duration updateInterval
});




}
/// @nodoc
class __$ProfileOptionsCopyWithImpl<$Res>
    implements _$ProfileOptionsCopyWith<$Res> {
  __$ProfileOptionsCopyWithImpl(this._self, this._then);

  final _ProfileOptions _self;
  final $Res Function(_ProfileOptions) _then;

/// Create a copy of ProfileOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? updateInterval = null,}) {
  return _then(_ProfileOptions(
updateInterval: null == updateInterval ? _self.updateInterval : updateInterval // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc
mixin _$SubscriptionInfo {

 int get upload; int get download; int get total; DateTime get expire;
/// Create a copy of SubscriptionInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionInfoCopyWith<SubscriptionInfo> get copyWith => _$SubscriptionInfoCopyWithImpl<SubscriptionInfo>(this as SubscriptionInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionInfo&&(identical(other.upload, _this.upload) || other.upload == _this.upload)&&(identical(other.download, _this.download) || other.download == _this.download)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.expire, _this.expire) || other.expire == _this.expire));
}


@override
int get hashCode {
  final _this = this as SubscriptionInfo;
  return Object.hash(runtimeType,_this.upload,_this.download,_this.total,_this.expire);
}

@override
String toString() {
  final _this = this as SubscriptionInfo;
  return 'SubscriptionInfo(upload: ${_this.upload}, download: ${_this.download}, total: ${_this.total}, expire: ${_this.expire})';
}


}

/// @nodoc
abstract mixin class $SubscriptionInfoCopyWith<$Res>  {
  factory $SubscriptionInfoCopyWith(SubscriptionInfo value, $Res Function(SubscriptionInfo) _then) = _$SubscriptionInfoCopyWithImpl;
@useResult
$Res call({
 int upload, int download, int total, DateTime expire
});




}
/// @nodoc
class _$SubscriptionInfoCopyWithImpl<$Res>
    implements $SubscriptionInfoCopyWith<$Res> {
  _$SubscriptionInfoCopyWithImpl(this._self, this._then);

  final SubscriptionInfo _self;
  final $Res Function(SubscriptionInfo) _then;

/// Create a copy of SubscriptionInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? upload = null,Object? download = null,Object? total = null,Object? expire = null,}) {
  return _then(SubscriptionInfo(
upload: null == upload ? _self.upload : upload // ignore: cast_nullable_to_non_nullable
as int,download: null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,expire: null == expire ? _self.expire : expire // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionInfo].
extension SubscriptionInfoPatterns on SubscriptionInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionInfo value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionInfo value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int upload,  int download,  int total,  DateTime expire)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionInfo() when $default != null:
return $default(_that.upload,_that.download,_that.total,_that.expire);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int upload,  int download,  int total,  DateTime expire)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionInfo():
return $default(_that.upload,_that.download,_that.total,_that.expire);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int upload,  int download,  int total,  DateTime expire)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionInfo() when $default != null:
return $default(_that.upload,_that.download,_that.total,_that.expire);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionInfo extends SubscriptionInfo {
  const _SubscriptionInfo({required this.upload, required this.download, required this.total, required this.expire}): super._();
  

@override final  int upload;
@override final  int download;
@override final  int total;
@override final  DateTime expire;

/// Create a copy of SubscriptionInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionInfoCopyWith<_SubscriptionInfo> get copyWith => __$SubscriptionInfoCopyWithImpl<_SubscriptionInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionInfo&&(identical(other.upload, upload) || other.upload == upload)&&(identical(other.download, download) || other.download == download)&&(identical(other.total, total) || other.total == total)&&(identical(other.expire, expire) || other.expire == expire));
}


@override
int get hashCode {
    return Object.hash(runtimeType,upload,download,total,expire);
}

@override
String toString() {
    return 'SubscriptionInfo(upload: $upload, download: $download, total: $total, expire: $expire)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionInfoCopyWith<$Res> implements $SubscriptionInfoCopyWith<$Res> {
  factory _$SubscriptionInfoCopyWith(_SubscriptionInfo value, $Res Function(_SubscriptionInfo) _then) = __$SubscriptionInfoCopyWithImpl;
@override @useResult
$Res call({
 int upload, int download, int total, DateTime expire
});




}
/// @nodoc
class __$SubscriptionInfoCopyWithImpl<$Res>
    implements _$SubscriptionInfoCopyWith<$Res> {
  __$SubscriptionInfoCopyWithImpl(this._self, this._then);

  final _SubscriptionInfo _self;
  final $Res Function(_SubscriptionInfo) _then;

/// Create a copy of SubscriptionInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? upload = null,Object? download = null,Object? total = null,Object? expire = null,}) {
  return _then(_SubscriptionInfo(
upload: null == upload ? _self.upload : upload // ignore: cast_nullable_to_non_nullable
as int,download: null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,expire: null == expire ? _self.expire : expire // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$UserOverride {

 int get version; String? get name; bool get isAutoUpdateDisable; int? get updateInterval;/// Single extra-security mode — `warp` or `psiphon`. They share one slot
/// because the core runs one chain mode at a time, mirroring the
/// `extra-security` subscription header.
 String? get extraSecurity;/// Enables TLS fragmentation using the user's own configured size/sleep.
/// Unlike the `fragment` subscription header it carries no values, since
/// the user's settings already hold them.
 bool? get enableFragment;/// How many of the profile's proxies run: the fastest of them by their first pings, the others
/// stopped; -1 runs them all. Null until the user chose, and then the subscription's `keep-top`
/// header decides, or the user is asked when the profile is big (see keep_top.dart).
 int? get keepTop;/// Lets keep top pick the fastest before every proxy is tested: once the ones still to test
/// were slower last time, and every one not tested in the last day has been. Null is on.
 bool? get keepTopQuick;/// Ends keep top's pick as soon as [keepTop] proxies answer, without testing the others: for
/// a large profile of which few work. Null is off.
 bool? get keepTopFirstFound;/// The countries keep top keeps proxies of (two-letter codes); null or empty for any.
 List<String>? get keepTopCountries;/// The protocols (sing-box types: `vless`, `hysteria2`, ...) of the profile's proxies that run,
/// and only them; null or empty for any. None of them left, they all run.
 List<String>? get keepTopProtocols;/// The transports (`tcp`, `ws`, `grpc`, `xhttp`, ...) of the profile's proxies that run, and
/// only them; a proxy with no transport to choose is of none. Null or empty for any.
 List<String>? get keepTopTransports;/// The tags of the profile's proxies keep top keeps loaded whatever their ping, beside the
/// fastest: the ones the user asked for in a proxy's details.
 List<String>? get keepTopPinned;/// The tags of the profile's proxies the user chose to run, and only them, whatever [keepTop]
/// says, while any of them is still in the profile. Null until the user chose some.
 List<String>? get keepTags;/// Windows/Linux: whether to prefer elevated admin_bgservice for privileged
/// proxy features. Subscription sync must not overwrite this field.
 UserAdminPreference get adminPreference;
/// Create a copy of UserOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserOverrideCopyWith<UserOverride> get copyWith => _$UserOverrideCopyWithImpl<UserOverride>(this as UserOverride, _$identity);

  /// Serializes this UserOverride to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserOverride;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserOverride&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isAutoUpdateDisable, _this.isAutoUpdateDisable) || other.isAutoUpdateDisable == _this.isAutoUpdateDisable)&&(identical(other.updateInterval, _this.updateInterval) || other.updateInterval == _this.updateInterval)&&(identical(other.extraSecurity, _this.extraSecurity) || other.extraSecurity == _this.extraSecurity)&&(identical(other.enableFragment, _this.enableFragment) || other.enableFragment == _this.enableFragment)&&(identical(other.keepTop, _this.keepTop) || other.keepTop == _this.keepTop)&&(identical(other.keepTopQuick, _this.keepTopQuick) || other.keepTopQuick == _this.keepTopQuick)&&(identical(other.keepTopFirstFound, _this.keepTopFirstFound) || other.keepTopFirstFound == _this.keepTopFirstFound)&&const DeepCollectionEquality().equals(other.keepTopCountries, _this.keepTopCountries)&&const DeepCollectionEquality().equals(other.keepTopProtocols, _this.keepTopProtocols)&&const DeepCollectionEquality().equals(other.keepTopTransports, _this.keepTopTransports)&&const DeepCollectionEquality().equals(other.keepTopPinned, _this.keepTopPinned)&&const DeepCollectionEquality().equals(other.keepTags, _this.keepTags)&&(identical(other.adminPreference, _this.adminPreference) || other.adminPreference == _this.adminPreference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserOverride;
  return Object.hash(runtimeType,_this.version,_this.name,_this.isAutoUpdateDisable,_this.updateInterval,_this.extraSecurity,_this.enableFragment,_this.keepTop,_this.keepTopQuick,_this.keepTopFirstFound,const DeepCollectionEquality().hash(_this.keepTopCountries),const DeepCollectionEquality().hash(_this.keepTopProtocols),const DeepCollectionEquality().hash(_this.keepTopTransports),const DeepCollectionEquality().hash(_this.keepTopPinned),const DeepCollectionEquality().hash(_this.keepTags),_this.adminPreference);
}

@override
String toString() {
  final _this = this as UserOverride;
  return 'UserOverride(version: ${_this.version}, name: ${_this.name}, isAutoUpdateDisable: ${_this.isAutoUpdateDisable}, updateInterval: ${_this.updateInterval}, extraSecurity: ${_this.extraSecurity}, enableFragment: ${_this.enableFragment}, keepTop: ${_this.keepTop}, keepTopQuick: ${_this.keepTopQuick}, keepTopFirstFound: ${_this.keepTopFirstFound}, keepTopCountries: ${_this.keepTopCountries}, keepTopProtocols: ${_this.keepTopProtocols}, keepTopTransports: ${_this.keepTopTransports}, keepTopPinned: ${_this.keepTopPinned}, keepTags: ${_this.keepTags}, adminPreference: ${_this.adminPreference})';
}


}

/// @nodoc
abstract mixin class $UserOverrideCopyWith<$Res>  {
  factory $UserOverrideCopyWith(UserOverride value, $Res Function(UserOverride) _then) = _$UserOverrideCopyWithImpl;
@useResult
$Res call({
 int version, String? name, bool isAutoUpdateDisable, int? updateInterval, String? extraSecurity, bool? enableFragment, int? keepTop, bool? keepTopQuick, bool? keepTopFirstFound, List<String>? keepTopCountries, List<String>? keepTopProtocols, List<String>? keepTopTransports, List<String>? keepTopPinned, List<String>? keepTags, UserAdminPreference adminPreference
});




}
/// @nodoc
class _$UserOverrideCopyWithImpl<$Res>
    implements $UserOverrideCopyWith<$Res> {
  _$UserOverrideCopyWithImpl(this._self, this._then);

  final UserOverride _self;
  final $Res Function(UserOverride) _then;

/// Create a copy of UserOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? name = freezed,Object? isAutoUpdateDisable = null,Object? updateInterval = freezed,Object? extraSecurity = freezed,Object? enableFragment = freezed,Object? keepTop = freezed,Object? keepTopQuick = freezed,Object? keepTopFirstFound = freezed,Object? keepTopCountries = freezed,Object? keepTopProtocols = freezed,Object? keepTopTransports = freezed,Object? keepTopPinned = freezed,Object? keepTags = freezed,Object? adminPreference = null,}) {
  return _then(UserOverride(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,isAutoUpdateDisable: null == isAutoUpdateDisable ? _self.isAutoUpdateDisable : isAutoUpdateDisable // ignore: cast_nullable_to_non_nullable
as bool,updateInterval: freezed == updateInterval ? _self.updateInterval : updateInterval // ignore: cast_nullable_to_non_nullable
as int?,extraSecurity: freezed == extraSecurity ? _self.extraSecurity : extraSecurity // ignore: cast_nullable_to_non_nullable
as String?,enableFragment: freezed == enableFragment ? _self.enableFragment : enableFragment // ignore: cast_nullable_to_non_nullable
as bool?,keepTop: freezed == keepTop ? _self.keepTop : keepTop // ignore: cast_nullable_to_non_nullable
as int?,keepTopQuick: freezed == keepTopQuick ? _self.keepTopQuick : keepTopQuick // ignore: cast_nullable_to_non_nullable
as bool?,keepTopFirstFound: freezed == keepTopFirstFound ? _self.keepTopFirstFound : keepTopFirstFound // ignore: cast_nullable_to_non_nullable
as bool?,keepTopCountries: freezed == keepTopCountries ? _self.keepTopCountries : keepTopCountries // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTopProtocols: freezed == keepTopProtocols ? _self.keepTopProtocols : keepTopProtocols // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTopTransports: freezed == keepTopTransports ? _self.keepTopTransports : keepTopTransports // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTopPinned: freezed == keepTopPinned ? _self.keepTopPinned : keepTopPinned // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTags: freezed == keepTags ? _self.keepTags : keepTags // ignore: cast_nullable_to_non_nullable
as List<String>?,adminPreference: null == adminPreference ? _self.adminPreference : adminPreference // ignore: cast_nullable_to_non_nullable
as UserAdminPreference,
  ));
}

}


/// Adds pattern-matching-related methods to [UserOverride].
extension UserOverridePatterns on UserOverride {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserOverride value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserOverride() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserOverride value)  $default,){
final _that = this;
switch (_that) {
case _UserOverride():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserOverride value)?  $default,){
final _that = this;
switch (_that) {
case _UserOverride() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  String? name,  bool isAutoUpdateDisable,  int? updateInterval,  String? extraSecurity,  bool? enableFragment,  int? keepTop,  bool? keepTopQuick,  bool? keepTopFirstFound,  List<String>? keepTopCountries,  List<String>? keepTopProtocols,  List<String>? keepTopTransports,  List<String>? keepTopPinned,  List<String>? keepTags,  UserAdminPreference adminPreference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserOverride() when $default != null:
return $default(_that.version,_that.name,_that.isAutoUpdateDisable,_that.updateInterval,_that.extraSecurity,_that.enableFragment,_that.keepTop,_that.keepTopQuick,_that.keepTopFirstFound,_that.keepTopCountries,_that.keepTopProtocols,_that.keepTopTransports,_that.keepTopPinned,_that.keepTags,_that.adminPreference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  String? name,  bool isAutoUpdateDisable,  int? updateInterval,  String? extraSecurity,  bool? enableFragment,  int? keepTop,  bool? keepTopQuick,  bool? keepTopFirstFound,  List<String>? keepTopCountries,  List<String>? keepTopProtocols,  List<String>? keepTopTransports,  List<String>? keepTopPinned,  List<String>? keepTags,  UserAdminPreference adminPreference)  $default,) {final _that = this;
switch (_that) {
case _UserOverride():
return $default(_that.version,_that.name,_that.isAutoUpdateDisable,_that.updateInterval,_that.extraSecurity,_that.enableFragment,_that.keepTop,_that.keepTopQuick,_that.keepTopFirstFound,_that.keepTopCountries,_that.keepTopProtocols,_that.keepTopTransports,_that.keepTopPinned,_that.keepTags,_that.adminPreference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  String? name,  bool isAutoUpdateDisable,  int? updateInterval,  String? extraSecurity,  bool? enableFragment,  int? keepTop,  bool? keepTopQuick,  bool? keepTopFirstFound,  List<String>? keepTopCountries,  List<String>? keepTopProtocols,  List<String>? keepTopTransports,  List<String>? keepTopPinned,  List<String>? keepTags,  UserAdminPreference adminPreference)?  $default,) {final _that = this;
switch (_that) {
case _UserOverride() when $default != null:
return $default(_that.version,_that.name,_that.isAutoUpdateDisable,_that.updateInterval,_that.extraSecurity,_that.enableFragment,_that.keepTop,_that.keepTopQuick,_that.keepTopFirstFound,_that.keepTopCountries,_that.keepTopProtocols,_that.keepTopTransports,_that.keepTopPinned,_that.keepTags,_that.adminPreference);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserOverride extends UserOverride {
  const _UserOverride({this.version = latestUserOverrideVersion, this.name, this.isAutoUpdateDisable = false, this.updateInterval, this.extraSecurity, this.enableFragment, this.keepTop, this.keepTopQuick, this.keepTopFirstFound,  List<String>? keepTopCountries,  List<String>? keepTopProtocols,  List<String>? keepTopTransports,  List<String>? keepTopPinned,  List<String>? keepTags, this.adminPreference = UserAdminPreference.unset}): _keepTopCountries = keepTopCountries,_keepTopProtocols = keepTopProtocols,_keepTopTransports = keepTopTransports,_keepTopPinned = keepTopPinned,_keepTags = keepTags,super._();
  factory _UserOverride.fromJson(Map<String, dynamic> json) => _$UserOverrideFromJson(json);

@override@JsonKey() final  int version;
@override final  String? name;
@override@JsonKey() final  bool isAutoUpdateDisable;
@override final  int? updateInterval;
/// Single extra-security mode — `warp` or `psiphon`. They share one slot
/// because the core runs one chain mode at a time, mirroring the
/// `extra-security` subscription header.
@override final  String? extraSecurity;
/// Enables TLS fragmentation using the user's own configured size/sleep.
/// Unlike the `fragment` subscription header it carries no values, since
/// the user's settings already hold them.
@override final  bool? enableFragment;
/// How many of the profile's proxies run: the fastest of them by their first pings, the others
/// stopped; -1 runs them all. Null until the user chose, and then the subscription's `keep-top`
/// header decides, or the user is asked when the profile is big (see keep_top.dart).
@override final  int? keepTop;
/// Lets keep top pick the fastest before every proxy is tested: once the ones still to test
/// were slower last time, and every one not tested in the last day has been. Null is on.
@override final  bool? keepTopQuick;
/// Ends keep top's pick as soon as [keepTop] proxies answer, without testing the others: for
/// a large profile of which few work. Null is off.
@override final  bool? keepTopFirstFound;
/// The countries keep top keeps proxies of (two-letter codes); null or empty for any.
 final  List<String>? _keepTopCountries;
/// The countries keep top keeps proxies of (two-letter codes); null or empty for any.
@override List<String>? get keepTopCountries {
  final value = _keepTopCountries;
  if (value == null) return null;
  if (_keepTopCountries is EqualUnmodifiableListView) return _keepTopCountries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The protocols (sing-box types: `vless`, `hysteria2`, ...) of the profile's proxies that run,
/// and only them; null or empty for any. None of them left, they all run.
 final  List<String>? _keepTopProtocols;
/// The protocols (sing-box types: `vless`, `hysteria2`, ...) of the profile's proxies that run,
/// and only them; null or empty for any. None of them left, they all run.
@override List<String>? get keepTopProtocols {
  final value = _keepTopProtocols;
  if (value == null) return null;
  if (_keepTopProtocols is EqualUnmodifiableListView) return _keepTopProtocols;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The transports (`tcp`, `ws`, `grpc`, `xhttp`, ...) of the profile's proxies that run, and
/// only them; a proxy with no transport to choose is of none. Null or empty for any.
 final  List<String>? _keepTopTransports;
/// The transports (`tcp`, `ws`, `grpc`, `xhttp`, ...) of the profile's proxies that run, and
/// only them; a proxy with no transport to choose is of none. Null or empty for any.
@override List<String>? get keepTopTransports {
  final value = _keepTopTransports;
  if (value == null) return null;
  if (_keepTopTransports is EqualUnmodifiableListView) return _keepTopTransports;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The tags of the profile's proxies keep top keeps loaded whatever their ping, beside the
/// fastest: the ones the user asked for in a proxy's details.
 final  List<String>? _keepTopPinned;
/// The tags of the profile's proxies keep top keeps loaded whatever their ping, beside the
/// fastest: the ones the user asked for in a proxy's details.
@override List<String>? get keepTopPinned {
  final value = _keepTopPinned;
  if (value == null) return null;
  if (_keepTopPinned is EqualUnmodifiableListView) return _keepTopPinned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The tags of the profile's proxies the user chose to run, and only them, whatever [keepTop]
/// says, while any of them is still in the profile. Null until the user chose some.
 final  List<String>? _keepTags;
/// The tags of the profile's proxies the user chose to run, and only them, whatever [keepTop]
/// says, while any of them is still in the profile. Null until the user chose some.
@override List<String>? get keepTags {
  final value = _keepTags;
  if (value == null) return null;
  if (_keepTags is EqualUnmodifiableListView) return _keepTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Windows/Linux: whether to prefer elevated admin_bgservice for privileged
/// proxy features. Subscription sync must not overwrite this field.
@override@JsonKey() final  UserAdminPreference adminPreference;

/// Create a copy of UserOverride
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserOverrideCopyWith<_UserOverride> get copyWith => __$UserOverrideCopyWithImpl<_UserOverride>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserOverrideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserOverride&&(identical(other.version, version) || other.version == version)&&(identical(other.name, name) || other.name == name)&&(identical(other.isAutoUpdateDisable, isAutoUpdateDisable) || other.isAutoUpdateDisable == isAutoUpdateDisable)&&(identical(other.updateInterval, updateInterval) || other.updateInterval == updateInterval)&&(identical(other.extraSecurity, extraSecurity) || other.extraSecurity == extraSecurity)&&(identical(other.enableFragment, enableFragment) || other.enableFragment == enableFragment)&&(identical(other.keepTop, keepTop) || other.keepTop == keepTop)&&(identical(other.keepTopQuick, keepTopQuick) || other.keepTopQuick == keepTopQuick)&&(identical(other.keepTopFirstFound, keepTopFirstFound) || other.keepTopFirstFound == keepTopFirstFound)&&const DeepCollectionEquality().equals(other.keepTopCountries, _keepTopCountries)&&const DeepCollectionEquality().equals(other.keepTopProtocols, _keepTopProtocols)&&const DeepCollectionEquality().equals(other.keepTopTransports, _keepTopTransports)&&const DeepCollectionEquality().equals(other.keepTopPinned, _keepTopPinned)&&const DeepCollectionEquality().equals(other.keepTags, _keepTags)&&(identical(other.adminPreference, adminPreference) || other.adminPreference == adminPreference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,name,isAutoUpdateDisable,updateInterval,extraSecurity,enableFragment,keepTop,keepTopQuick,keepTopFirstFound,const DeepCollectionEquality().hash(_keepTopCountries),const DeepCollectionEquality().hash(_keepTopProtocols),const DeepCollectionEquality().hash(_keepTopTransports),const DeepCollectionEquality().hash(_keepTopPinned),const DeepCollectionEquality().hash(_keepTags),adminPreference);
}

@override
String toString() {
    return 'UserOverride(version: $version, name: $name, isAutoUpdateDisable: $isAutoUpdateDisable, updateInterval: $updateInterval, extraSecurity: $extraSecurity, enableFragment: $enableFragment, keepTop: $keepTop, keepTopQuick: $keepTopQuick, keepTopFirstFound: $keepTopFirstFound, keepTopCountries: $keepTopCountries, keepTopProtocols: $keepTopProtocols, keepTopTransports: $keepTopTransports, keepTopPinned: $keepTopPinned, keepTags: $keepTags, adminPreference: $adminPreference)';
}


}

/// @nodoc
abstract mixin class _$UserOverrideCopyWith<$Res> implements $UserOverrideCopyWith<$Res> {
  factory _$UserOverrideCopyWith(_UserOverride value, $Res Function(_UserOverride) _then) = __$UserOverrideCopyWithImpl;
@override @useResult
$Res call({
 int version, String? name, bool isAutoUpdateDisable, int? updateInterval, String? extraSecurity, bool? enableFragment, int? keepTop, bool? keepTopQuick, bool? keepTopFirstFound, List<String>? keepTopCountries, List<String>? keepTopProtocols, List<String>? keepTopTransports, List<String>? keepTopPinned, List<String>? keepTags, UserAdminPreference adminPreference
});




}
/// @nodoc
class __$UserOverrideCopyWithImpl<$Res>
    implements _$UserOverrideCopyWith<$Res> {
  __$UserOverrideCopyWithImpl(this._self, this._then);

  final _UserOverride _self;
  final $Res Function(_UserOverride) _then;

/// Create a copy of UserOverride
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? name = freezed,Object? isAutoUpdateDisable = null,Object? updateInterval = freezed,Object? extraSecurity = freezed,Object? enableFragment = freezed,Object? keepTop = freezed,Object? keepTopQuick = freezed,Object? keepTopFirstFound = freezed,Object? keepTopCountries = freezed,Object? keepTopProtocols = freezed,Object? keepTopTransports = freezed,Object? keepTopPinned = freezed,Object? keepTags = freezed,Object? adminPreference = null,}) {
  return _then(_UserOverride(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,isAutoUpdateDisable: null == isAutoUpdateDisable ? _self.isAutoUpdateDisable : isAutoUpdateDisable // ignore: cast_nullable_to_non_nullable
as bool,updateInterval: freezed == updateInterval ? _self.updateInterval : updateInterval // ignore: cast_nullable_to_non_nullable
as int?,extraSecurity: freezed == extraSecurity ? _self.extraSecurity : extraSecurity // ignore: cast_nullable_to_non_nullable
as String?,enableFragment: freezed == enableFragment ? _self.enableFragment : enableFragment // ignore: cast_nullable_to_non_nullable
as bool?,keepTop: freezed == keepTop ? _self.keepTop : keepTop // ignore: cast_nullable_to_non_nullable
as int?,keepTopQuick: freezed == keepTopQuick ? _self.keepTopQuick : keepTopQuick // ignore: cast_nullable_to_non_nullable
as bool?,keepTopFirstFound: freezed == keepTopFirstFound ? _self.keepTopFirstFound : keepTopFirstFound // ignore: cast_nullable_to_non_nullable
as bool?,keepTopCountries: freezed == keepTopCountries ? _self._keepTopCountries : keepTopCountries // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTopProtocols: freezed == keepTopProtocols ? _self._keepTopProtocols : keepTopProtocols // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTopTransports: freezed == keepTopTransports ? _self._keepTopTransports : keepTopTransports // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTopPinned: freezed == keepTopPinned ? _self._keepTopPinned : keepTopPinned // ignore: cast_nullable_to_non_nullable
as List<String>?,keepTags: freezed == keepTags ? _self._keepTags : keepTags // ignore: cast_nullable_to_non_nullable
as List<String>?,adminPreference: null == adminPreference ? _self.adminPreference : adminPreference // ignore: cast_nullable_to_non_nullable
as UserAdminPreference,
  ));
}


}

// dart format on
