// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'remote_version_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RemoteVersionEntity {

 String get version; String get buildNumber; String get releaseTag; bool get preRelease; String get url; DateTime get publishedAt; Environment get flavor; List<ReleaseAsset> get assets;/// The "Change Logs" section of the release notes, in Markdown; null when they have none.
 String? get changelog;
/// Create a copy of RemoteVersionEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteVersionEntityCopyWith<RemoteVersionEntity> get copyWith => _$RemoteVersionEntityCopyWithImpl<RemoteVersionEntity>(this as RemoteVersionEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RemoteVersionEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteVersionEntity&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.buildNumber, _this.buildNumber) || other.buildNumber == _this.buildNumber)&&(identical(other.releaseTag, _this.releaseTag) || other.releaseTag == _this.releaseTag)&&(identical(other.preRelease, _this.preRelease) || other.preRelease == _this.preRelease)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.flavor, _this.flavor) || other.flavor == _this.flavor)&&const DeepCollectionEquality().equals(other.assets, _this.assets)&&(identical(other.changelog, _this.changelog) || other.changelog == _this.changelog));
}


@override
int get hashCode {
  final _this = this as RemoteVersionEntity;
  return Object.hash(runtimeType,_this.version,_this.buildNumber,_this.releaseTag,_this.preRelease,_this.url,_this.publishedAt,_this.flavor,const DeepCollectionEquality().hash(_this.assets),_this.changelog);
}

@override
String toString() {
  final _this = this as RemoteVersionEntity;
  return 'RemoteVersionEntity(version: ${_this.version}, buildNumber: ${_this.buildNumber}, releaseTag: ${_this.releaseTag}, preRelease: ${_this.preRelease}, url: ${_this.url}, publishedAt: ${_this.publishedAt}, flavor: ${_this.flavor}, assets: ${_this.assets}, changelog: ${_this.changelog})';
}


}

/// @nodoc
abstract mixin class $RemoteVersionEntityCopyWith<$Res>  {
  factory $RemoteVersionEntityCopyWith(RemoteVersionEntity value, $Res Function(RemoteVersionEntity) _then) = _$RemoteVersionEntityCopyWithImpl;
@useResult
$Res call({
 String version, String buildNumber, String releaseTag, bool preRelease, String url, DateTime publishedAt, Environment flavor, List<ReleaseAsset> assets, String? changelog
});




}
/// @nodoc
class _$RemoteVersionEntityCopyWithImpl<$Res>
    implements $RemoteVersionEntityCopyWith<$Res> {
  _$RemoteVersionEntityCopyWithImpl(this._self, this._then);

  final RemoteVersionEntity _self;
  final $Res Function(RemoteVersionEntity) _then;

/// Create a copy of RemoteVersionEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? buildNumber = null,Object? releaseTag = null,Object? preRelease = null,Object? url = null,Object? publishedAt = null,Object? flavor = null,Object? assets = null,Object? changelog = freezed,}) {
  return _then(RemoteVersionEntity(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,buildNumber: null == buildNumber ? _self.buildNumber : buildNumber // ignore: cast_nullable_to_non_nullable
as String,releaseTag: null == releaseTag ? _self.releaseTag : releaseTag // ignore: cast_nullable_to_non_nullable
as String,preRelease: null == preRelease ? _self.preRelease : preRelease // ignore: cast_nullable_to_non_nullable
as bool,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,flavor: null == flavor ? _self.flavor : flavor // ignore: cast_nullable_to_non_nullable
as Environment,assets: null == assets ? _self.assets : assets // ignore: cast_nullable_to_non_nullable
as List<ReleaseAsset>,changelog: freezed == changelog ? _self.changelog : changelog // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RemoteVersionEntity].
extension RemoteVersionEntityPatterns on RemoteVersionEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RemoteVersionEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemoteVersionEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RemoteVersionEntity value)  $default,){
final _that = this;
switch (_that) {
case _RemoteVersionEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RemoteVersionEntity value)?  $default,){
final _that = this;
switch (_that) {
case _RemoteVersionEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  String buildNumber,  String releaseTag,  bool preRelease,  String url,  DateTime publishedAt,  Environment flavor,  List<ReleaseAsset> assets,  String? changelog)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemoteVersionEntity() when $default != null:
return $default(_that.version,_that.buildNumber,_that.releaseTag,_that.preRelease,_that.url,_that.publishedAt,_that.flavor,_that.assets,_that.changelog);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  String buildNumber,  String releaseTag,  bool preRelease,  String url,  DateTime publishedAt,  Environment flavor,  List<ReleaseAsset> assets,  String? changelog)  $default,) {final _that = this;
switch (_that) {
case _RemoteVersionEntity():
return $default(_that.version,_that.buildNumber,_that.releaseTag,_that.preRelease,_that.url,_that.publishedAt,_that.flavor,_that.assets,_that.changelog);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  String buildNumber,  String releaseTag,  bool preRelease,  String url,  DateTime publishedAt,  Environment flavor,  List<ReleaseAsset> assets,  String? changelog)?  $default,) {final _that = this;
switch (_that) {
case _RemoteVersionEntity() when $default != null:
return $default(_that.version,_that.buildNumber,_that.releaseTag,_that.preRelease,_that.url,_that.publishedAt,_that.flavor,_that.assets,_that.changelog);case _:
  return null;

}
}

}

/// @nodoc


class _RemoteVersionEntity extends RemoteVersionEntity {
  const _RemoteVersionEntity({required this.version, required this.buildNumber, required this.releaseTag, required this.preRelease, required this.url, required this.publishedAt, required this.flavor,  List<ReleaseAsset> assets = const <ReleaseAsset>[], this.changelog}): _assets = assets,super._();
  

@override final  String version;
@override final  String buildNumber;
@override final  String releaseTag;
@override final  bool preRelease;
@override final  String url;
@override final  DateTime publishedAt;
@override final  Environment flavor;
 final  List<ReleaseAsset> _assets;
@override@JsonKey() List<ReleaseAsset> get assets {
  if (_assets is EqualUnmodifiableListView) return _assets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assets);
}

/// The "Change Logs" section of the release notes, in Markdown; null when they have none.
@override final  String? changelog;

/// Create a copy of RemoteVersionEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemoteVersionEntityCopyWith<_RemoteVersionEntity> get copyWith => __$RemoteVersionEntityCopyWithImpl<_RemoteVersionEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemoteVersionEntity&&(identical(other.version, version) || other.version == version)&&(identical(other.buildNumber, buildNumber) || other.buildNumber == buildNumber)&&(identical(other.releaseTag, releaseTag) || other.releaseTag == releaseTag)&&(identical(other.preRelease, preRelease) || other.preRelease == preRelease)&&(identical(other.url, url) || other.url == url)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.flavor, flavor) || other.flavor == flavor)&&const DeepCollectionEquality().equals(other.assets, _assets)&&(identical(other.changelog, changelog) || other.changelog == changelog));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version,buildNumber,releaseTag,preRelease,url,publishedAt,flavor,const DeepCollectionEquality().hash(_assets),changelog);
}

@override
String toString() {
    return 'RemoteVersionEntity(version: $version, buildNumber: $buildNumber, releaseTag: $releaseTag, preRelease: $preRelease, url: $url, publishedAt: $publishedAt, flavor: $flavor, assets: $assets, changelog: $changelog)';
}


}

/// @nodoc
abstract mixin class _$RemoteVersionEntityCopyWith<$Res> implements $RemoteVersionEntityCopyWith<$Res> {
  factory _$RemoteVersionEntityCopyWith(_RemoteVersionEntity value, $Res Function(_RemoteVersionEntity) _then) = __$RemoteVersionEntityCopyWithImpl;
@override @useResult
$Res call({
 String version, String buildNumber, String releaseTag, bool preRelease, String url, DateTime publishedAt, Environment flavor, List<ReleaseAsset> assets, String? changelog
});




}
/// @nodoc
class __$RemoteVersionEntityCopyWithImpl<$Res>
    implements _$RemoteVersionEntityCopyWith<$Res> {
  __$RemoteVersionEntityCopyWithImpl(this._self, this._then);

  final _RemoteVersionEntity _self;
  final $Res Function(_RemoteVersionEntity) _then;

/// Create a copy of RemoteVersionEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? buildNumber = null,Object? releaseTag = null,Object? preRelease = null,Object? url = null,Object? publishedAt = null,Object? flavor = null,Object? assets = null,Object? changelog = freezed,}) {
  return _then(_RemoteVersionEntity(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,buildNumber: null == buildNumber ? _self.buildNumber : buildNumber // ignore: cast_nullable_to_non_nullable
as String,releaseTag: null == releaseTag ? _self.releaseTag : releaseTag // ignore: cast_nullable_to_non_nullable
as String,preRelease: null == preRelease ? _self.preRelease : preRelease // ignore: cast_nullable_to_non_nullable
as bool,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,flavor: null == flavor ? _self.flavor : flavor // ignore: cast_nullable_to_non_nullable
as Environment,assets: null == assets ? _self._assets : assets // ignore: cast_nullable_to_non_nullable
as List<ReleaseAsset>,changelog: freezed == changelog ? _self.changelog : changelog // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
