// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'free_profiles_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FreeProfilesModel implements DiagnosticableTreeMixin {

 List<FreeProfile> get profiles;
/// Create a copy of FreeProfilesModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FreeProfilesModelCopyWith<FreeProfilesModel> get copyWith => _$FreeProfilesModelCopyWithImpl<FreeProfilesModel>(this as FreeProfilesModel, _$identity);

  /// Serializes this FreeProfilesModel to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as FreeProfilesModel;
  properties
    ..add(DiagnosticsProperty('type', 'FreeProfilesModel'))
    ..add(DiagnosticsProperty('profiles', _this.profiles));
}

@override
bool operator ==(Object other) {
  final _this = this as FreeProfilesModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FreeProfilesModel&&const DeepCollectionEquality().equals(other.profiles, _this.profiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FreeProfilesModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.profiles));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as FreeProfilesModel;
  return 'FreeProfilesModel(profiles: ${_this.profiles})';
}


}

/// @nodoc
abstract mixin class $FreeProfilesModelCopyWith<$Res>  {
  factory $FreeProfilesModelCopyWith(FreeProfilesModel value, $Res Function(FreeProfilesModel) _then) = _$FreeProfilesModelCopyWithImpl;
@useResult
$Res call({
 List<FreeProfile> profiles
});




}
/// @nodoc
class _$FreeProfilesModelCopyWithImpl<$Res>
    implements $FreeProfilesModelCopyWith<$Res> {
  _$FreeProfilesModelCopyWithImpl(this._self, this._then);

  final FreeProfilesModel _self;
  final $Res Function(FreeProfilesModel) _then;

/// Create a copy of FreeProfilesModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profiles = null,}) {
  return _then(FreeProfilesModel(
profiles: null == profiles ? _self.profiles : profiles // ignore: cast_nullable_to_non_nullable
as List<FreeProfile>,
  ));
}

}


/// Adds pattern-matching-related methods to [FreeProfilesModel].
extension FreeProfilesModelPatterns on FreeProfilesModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FreeProfilesModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FreeProfilesModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FreeProfilesModel value)  $default,){
final _that = this;
switch (_that) {
case _FreeProfilesModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FreeProfilesModel value)?  $default,){
final _that = this;
switch (_that) {
case _FreeProfilesModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FreeProfile> profiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FreeProfilesModel() when $default != null:
return $default(_that.profiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FreeProfile> profiles)  $default,) {final _that = this;
switch (_that) {
case _FreeProfilesModel():
return $default(_that.profiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FreeProfile> profiles)?  $default,) {final _that = this;
switch (_that) {
case _FreeProfilesModel() when $default != null:
return $default(_that.profiles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FreeProfilesModel with DiagnosticableTreeMixin implements FreeProfilesModel {
  const _FreeProfilesModel({required  List<FreeProfile> profiles}): _profiles = profiles;
  factory _FreeProfilesModel.fromJson(Map<String, dynamic> json) => _$FreeProfilesModelFromJson(json);

 final  List<FreeProfile> _profiles;
@override List<FreeProfile> get profiles {
  if (_profiles is EqualUnmodifiableListView) return _profiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profiles);
}


/// Create a copy of FreeProfilesModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FreeProfilesModelCopyWith<_FreeProfilesModel> get copyWith => __$FreeProfilesModelCopyWithImpl<_FreeProfilesModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FreeProfilesModelToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'FreeProfilesModel'))
    ..add(DiagnosticsProperty('profiles', profiles));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FreeProfilesModel&&const DeepCollectionEquality().equals(other.profiles, _profiles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_profiles));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'FreeProfilesModel(profiles: $profiles)';
}


}

/// @nodoc
abstract mixin class _$FreeProfilesModelCopyWith<$Res> implements $FreeProfilesModelCopyWith<$Res> {
  factory _$FreeProfilesModelCopyWith(_FreeProfilesModel value, $Res Function(_FreeProfilesModel) _then) = __$FreeProfilesModelCopyWithImpl;
@override @useResult
$Res call({
 List<FreeProfile> profiles
});




}
/// @nodoc
class __$FreeProfilesModelCopyWithImpl<$Res>
    implements _$FreeProfilesModelCopyWith<$Res> {
  __$FreeProfilesModelCopyWithImpl(this._self, this._then);

  final _FreeProfilesModel _self;
  final $Res Function(_FreeProfilesModel) _then;

/// Create a copy of FreeProfilesModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profiles = null,}) {
  return _then(_FreeProfilesModel(
profiles: null == profiles ? _self._profiles : profiles // ignore: cast_nullable_to_non_nullable
as List<FreeProfile>,
  ));
}


}


/// @nodoc
mixin _$FreeProfile implements DiagnosticableTreeMixin {

 List<String> get region; StringByLocale get title; String get sublink; ListOfStringByLocale get tags; StringByLocale get consent;@JsonKey(name: 'needed_features') List<String>? get neededFeatures;
/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FreeProfileCopyWith<FreeProfile> get copyWith => _$FreeProfileCopyWithImpl<FreeProfile>(this as FreeProfile, _$identity);

  /// Serializes this FreeProfile to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as FreeProfile;
  properties
    ..add(DiagnosticsProperty('type', 'FreeProfile'))
    ..add(DiagnosticsProperty('region', _this.region))..add(DiagnosticsProperty('title', _this.title))..add(DiagnosticsProperty('sublink', _this.sublink))..add(DiagnosticsProperty('tags', _this.tags))..add(DiagnosticsProperty('consent', _this.consent))..add(DiagnosticsProperty('neededFeatures', _this.neededFeatures));
}

@override
bool operator ==(Object other) {
  final _this = this as FreeProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FreeProfile&&const DeepCollectionEquality().equals(other.region, _this.region)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.sublink, _this.sublink) || other.sublink == _this.sublink)&&(identical(other.tags, _this.tags) || other.tags == _this.tags)&&(identical(other.consent, _this.consent) || other.consent == _this.consent)&&const DeepCollectionEquality().equals(other.neededFeatures, _this.neededFeatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FreeProfile;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.region),_this.title,_this.sublink,_this.tags,_this.consent,const DeepCollectionEquality().hash(_this.neededFeatures));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as FreeProfile;
  return 'FreeProfile(region: ${_this.region}, title: ${_this.title}, sublink: ${_this.sublink}, tags: ${_this.tags}, consent: ${_this.consent}, neededFeatures: ${_this.neededFeatures})';
}


}

/// @nodoc
abstract mixin class $FreeProfileCopyWith<$Res>  {
  factory $FreeProfileCopyWith(FreeProfile value, $Res Function(FreeProfile) _then) = _$FreeProfileCopyWithImpl;
@useResult
$Res call({
 List<String> region, StringByLocale title, String sublink, ListOfStringByLocale tags, StringByLocale consent,@JsonKey(name: 'needed_features') List<String>? neededFeatures
});


$StringByLocaleCopyWith<$Res> get title;$ListOfStringByLocaleCopyWith<$Res> get tags;$StringByLocaleCopyWith<$Res> get consent;

}
/// @nodoc
class _$FreeProfileCopyWithImpl<$Res>
    implements $FreeProfileCopyWith<$Res> {
  _$FreeProfileCopyWithImpl(this._self, this._then);

  final FreeProfile _self;
  final $Res Function(FreeProfile) _then;

/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? region = null,Object? title = null,Object? sublink = null,Object? tags = null,Object? consent = null,Object? neededFeatures = freezed,}) {
  return _then(FreeProfile(
region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as List<String>,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringByLocale,sublink: null == sublink ? _self.sublink : sublink // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as ListOfStringByLocale,consent: null == consent ? _self.consent : consent // ignore: cast_nullable_to_non_nullable
as StringByLocale,neededFeatures: freezed == neededFeatures ? _self.neededFeatures : neededFeatures // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}
/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringByLocaleCopyWith<$Res> get title {
  
  return $StringByLocaleCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListOfStringByLocaleCopyWith<$Res> get tags {
  
  return $ListOfStringByLocaleCopyWith<$Res>(_self.tags, (value) {
    return _then(_self.copyWith(tags: value));
  });
}/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringByLocaleCopyWith<$Res> get consent {
  
  return $StringByLocaleCopyWith<$Res>(_self.consent, (value) {
    return _then(_self.copyWith(consent: value));
  });
}
}


/// Adds pattern-matching-related methods to [FreeProfile].
extension FreeProfilePatterns on FreeProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FreeProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FreeProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FreeProfile value)  $default,){
final _that = this;
switch (_that) {
case _FreeProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FreeProfile value)?  $default,){
final _that = this;
switch (_that) {
case _FreeProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> region,  StringByLocale title,  String sublink,  ListOfStringByLocale tags,  StringByLocale consent, @JsonKey(name: 'needed_features')  List<String>? neededFeatures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FreeProfile() when $default != null:
return $default(_that.region,_that.title,_that.sublink,_that.tags,_that.consent,_that.neededFeatures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> region,  StringByLocale title,  String sublink,  ListOfStringByLocale tags,  StringByLocale consent, @JsonKey(name: 'needed_features')  List<String>? neededFeatures)  $default,) {final _that = this;
switch (_that) {
case _FreeProfile():
return $default(_that.region,_that.title,_that.sublink,_that.tags,_that.consent,_that.neededFeatures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> region,  StringByLocale title,  String sublink,  ListOfStringByLocale tags,  StringByLocale consent, @JsonKey(name: 'needed_features')  List<String>? neededFeatures)?  $default,) {final _that = this;
switch (_that) {
case _FreeProfile() when $default != null:
return $default(_that.region,_that.title,_that.sublink,_that.tags,_that.consent,_that.neededFeatures);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FreeProfile with DiagnosticableTreeMixin implements FreeProfile {
  const _FreeProfile({required  List<String> region, required this.title, required this.sublink, required this.tags, required this.consent, @JsonKey(name: 'needed_features')  List<String>? neededFeatures}): _region = region,_neededFeatures = neededFeatures;
  factory _FreeProfile.fromJson(Map<String, dynamic> json) => _$FreeProfileFromJson(json);

 final  List<String> _region;
@override List<String> get region {
  if (_region is EqualUnmodifiableListView) return _region;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_region);
}

@override final  StringByLocale title;
@override final  String sublink;
@override final  ListOfStringByLocale tags;
@override final  StringByLocale consent;
 final  List<String>? _neededFeatures;
@override@JsonKey(name: 'needed_features') List<String>? get neededFeatures {
  final value = _neededFeatures;
  if (value == null) return null;
  if (_neededFeatures is EqualUnmodifiableListView) return _neededFeatures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FreeProfileCopyWith<_FreeProfile> get copyWith => __$FreeProfileCopyWithImpl<_FreeProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FreeProfileToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'FreeProfile'))
    ..add(DiagnosticsProperty('region', region))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('sublink', sublink))..add(DiagnosticsProperty('tags', tags))..add(DiagnosticsProperty('consent', consent))..add(DiagnosticsProperty('neededFeatures', neededFeatures));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FreeProfile&&const DeepCollectionEquality().equals(other.region, _region)&&(identical(other.title, title) || other.title == title)&&(identical(other.sublink, sublink) || other.sublink == sublink)&&(identical(other.tags, tags) || other.tags == tags)&&(identical(other.consent, consent) || other.consent == consent)&&const DeepCollectionEquality().equals(other.neededFeatures, _neededFeatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_region),title,sublink,tags,consent,const DeepCollectionEquality().hash(_neededFeatures));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'FreeProfile(region: $region, title: $title, sublink: $sublink, tags: $tags, consent: $consent, neededFeatures: $neededFeatures)';
}


}

/// @nodoc
abstract mixin class _$FreeProfileCopyWith<$Res> implements $FreeProfileCopyWith<$Res> {
  factory _$FreeProfileCopyWith(_FreeProfile value, $Res Function(_FreeProfile) _then) = __$FreeProfileCopyWithImpl;
@override @useResult
$Res call({
 List<String> region, StringByLocale title, String sublink, ListOfStringByLocale tags, StringByLocale consent,@JsonKey(name: 'needed_features') List<String>? neededFeatures
});


@override $StringByLocaleCopyWith<$Res> get title;@override $ListOfStringByLocaleCopyWith<$Res> get tags;@override $StringByLocaleCopyWith<$Res> get consent;

}
/// @nodoc
class __$FreeProfileCopyWithImpl<$Res>
    implements _$FreeProfileCopyWith<$Res> {
  __$FreeProfileCopyWithImpl(this._self, this._then);

  final _FreeProfile _self;
  final $Res Function(_FreeProfile) _then;

/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? region = null,Object? title = null,Object? sublink = null,Object? tags = null,Object? consent = null,Object? neededFeatures = freezed,}) {
  return _then(_FreeProfile(
region: null == region ? _self._region : region // ignore: cast_nullable_to_non_nullable
as List<String>,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as StringByLocale,sublink: null == sublink ? _self.sublink : sublink // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as ListOfStringByLocale,consent: null == consent ? _self.consent : consent // ignore: cast_nullable_to_non_nullable
as StringByLocale,neededFeatures: freezed == neededFeatures ? _self._neededFeatures : neededFeatures // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringByLocaleCopyWith<$Res> get title {
  
  return $StringByLocaleCopyWith<$Res>(_self.title, (value) {
    return _then(_self.copyWith(title: value));
  });
}/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListOfStringByLocaleCopyWith<$Res> get tags {
  
  return $ListOfStringByLocaleCopyWith<$Res>(_self.tags, (value) {
    return _then(_self.copyWith(tags: value));
  });
}/// Create a copy of FreeProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StringByLocaleCopyWith<$Res> get consent {
  
  return $StringByLocaleCopyWith<$Res>(_self.consent, (value) {
    return _then(_self.copyWith(consent: value));
  });
}
}


/// @nodoc
mixin _$StringByLocale implements DiagnosticableTreeMixin {

 String get en; String get fa;
/// Create a copy of StringByLocale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StringByLocaleCopyWith<StringByLocale> get copyWith => _$StringByLocaleCopyWithImpl<StringByLocale>(this as StringByLocale, _$identity);

  /// Serializes this StringByLocale to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as StringByLocale;
  properties
    ..add(DiagnosticsProperty('type', 'StringByLocale'))
    ..add(DiagnosticsProperty('en', _this.en))..add(DiagnosticsProperty('fa', _this.fa));
}

@override
bool operator ==(Object other) {
  final _this = this as StringByLocale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StringByLocale&&(identical(other.en, _this.en) || other.en == _this.en)&&(identical(other.fa, _this.fa) || other.fa == _this.fa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StringByLocale;
  return Object.hash(runtimeType,_this.en,_this.fa);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as StringByLocale;
  return 'StringByLocale(en: ${_this.en}, fa: ${_this.fa})';
}


}

/// @nodoc
abstract mixin class $StringByLocaleCopyWith<$Res>  {
  factory $StringByLocaleCopyWith(StringByLocale value, $Res Function(StringByLocale) _then) = _$StringByLocaleCopyWithImpl;
@useResult
$Res call({
 String en, String fa
});




}
/// @nodoc
class _$StringByLocaleCopyWithImpl<$Res>
    implements $StringByLocaleCopyWith<$Res> {
  _$StringByLocaleCopyWithImpl(this._self, this._then);

  final StringByLocale _self;
  final $Res Function(StringByLocale) _then;

/// Create a copy of StringByLocale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? en = null,Object? fa = null,}) {
  return _then(StringByLocale(
en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,fa: null == fa ? _self.fa : fa // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StringByLocale].
extension StringByLocalePatterns on StringByLocale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StringByLocale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StringByLocale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StringByLocale value)  $default,){
final _that = this;
switch (_that) {
case _StringByLocale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StringByLocale value)?  $default,){
final _that = this;
switch (_that) {
case _StringByLocale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String en,  String fa)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StringByLocale() when $default != null:
return $default(_that.en,_that.fa);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String en,  String fa)  $default,) {final _that = this;
switch (_that) {
case _StringByLocale():
return $default(_that.en,_that.fa);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String en,  String fa)?  $default,) {final _that = this;
switch (_that) {
case _StringByLocale() when $default != null:
return $default(_that.en,_that.fa);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StringByLocale with DiagnosticableTreeMixin implements StringByLocale {
  const _StringByLocale({required this.en, required this.fa});
  factory _StringByLocale.fromJson(Map<String, dynamic> json) => _$StringByLocaleFromJson(json);

@override final  String en;
@override final  String fa;

/// Create a copy of StringByLocale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StringByLocaleCopyWith<_StringByLocale> get copyWith => __$StringByLocaleCopyWithImpl<_StringByLocale>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StringByLocaleToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'StringByLocale'))
    ..add(DiagnosticsProperty('en', en))..add(DiagnosticsProperty('fa', fa));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StringByLocale&&(identical(other.en, en) || other.en == en)&&(identical(other.fa, fa) || other.fa == fa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,en,fa);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'StringByLocale(en: $en, fa: $fa)';
}


}

/// @nodoc
abstract mixin class _$StringByLocaleCopyWith<$Res> implements $StringByLocaleCopyWith<$Res> {
  factory _$StringByLocaleCopyWith(_StringByLocale value, $Res Function(_StringByLocale) _then) = __$StringByLocaleCopyWithImpl;
@override @useResult
$Res call({
 String en, String fa
});




}
/// @nodoc
class __$StringByLocaleCopyWithImpl<$Res>
    implements _$StringByLocaleCopyWith<$Res> {
  __$StringByLocaleCopyWithImpl(this._self, this._then);

  final _StringByLocale _self;
  final $Res Function(_StringByLocale) _then;

/// Create a copy of StringByLocale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? en = null,Object? fa = null,}) {
  return _then(_StringByLocale(
en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,fa: null == fa ? _self.fa : fa // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ListOfStringByLocale implements DiagnosticableTreeMixin {

 List<String> get en; List<String> get fa;
/// Create a copy of ListOfStringByLocale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListOfStringByLocaleCopyWith<ListOfStringByLocale> get copyWith => _$ListOfStringByLocaleCopyWithImpl<ListOfStringByLocale>(this as ListOfStringByLocale, _$identity);

  /// Serializes this ListOfStringByLocale to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as ListOfStringByLocale;
  properties
    ..add(DiagnosticsProperty('type', 'ListOfStringByLocale'))
    ..add(DiagnosticsProperty('en', _this.en))..add(DiagnosticsProperty('fa', _this.fa));
}

@override
bool operator ==(Object other) {
  final _this = this as ListOfStringByLocale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListOfStringByLocale&&const DeepCollectionEquality().equals(other.en, _this.en)&&const DeepCollectionEquality().equals(other.fa, _this.fa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListOfStringByLocale;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.en),const DeepCollectionEquality().hash(_this.fa));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as ListOfStringByLocale;
  return 'ListOfStringByLocale(en: ${_this.en}, fa: ${_this.fa})';
}


}

/// @nodoc
abstract mixin class $ListOfStringByLocaleCopyWith<$Res>  {
  factory $ListOfStringByLocaleCopyWith(ListOfStringByLocale value, $Res Function(ListOfStringByLocale) _then) = _$ListOfStringByLocaleCopyWithImpl;
@useResult
$Res call({
 List<String> en, List<String> fa
});




}
/// @nodoc
class _$ListOfStringByLocaleCopyWithImpl<$Res>
    implements $ListOfStringByLocaleCopyWith<$Res> {
  _$ListOfStringByLocaleCopyWithImpl(this._self, this._then);

  final ListOfStringByLocale _self;
  final $Res Function(ListOfStringByLocale) _then;

/// Create a copy of ListOfStringByLocale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? en = null,Object? fa = null,}) {
  return _then(ListOfStringByLocale(
en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as List<String>,fa: null == fa ? _self.fa : fa // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ListOfStringByLocale].
extension ListOfStringByLocalePatterns on ListOfStringByLocale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListOfStringByLocale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListOfStringByLocale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListOfStringByLocale value)  $default,){
final _that = this;
switch (_that) {
case _ListOfStringByLocale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListOfStringByLocale value)?  $default,){
final _that = this;
switch (_that) {
case _ListOfStringByLocale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> en,  List<String> fa)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListOfStringByLocale() when $default != null:
return $default(_that.en,_that.fa);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> en,  List<String> fa)  $default,) {final _that = this;
switch (_that) {
case _ListOfStringByLocale():
return $default(_that.en,_that.fa);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> en,  List<String> fa)?  $default,) {final _that = this;
switch (_that) {
case _ListOfStringByLocale() when $default != null:
return $default(_that.en,_that.fa);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListOfStringByLocale with DiagnosticableTreeMixin implements ListOfStringByLocale {
  const _ListOfStringByLocale({required  List<String> en, required  List<String> fa}): _en = en,_fa = fa;
  factory _ListOfStringByLocale.fromJson(Map<String, dynamic> json) => _$ListOfStringByLocaleFromJson(json);

 final  List<String> _en;
@override List<String> get en {
  if (_en is EqualUnmodifiableListView) return _en;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_en);
}

 final  List<String> _fa;
@override List<String> get fa {
  if (_fa is EqualUnmodifiableListView) return _fa;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fa);
}


/// Create a copy of ListOfStringByLocale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListOfStringByLocaleCopyWith<_ListOfStringByLocale> get copyWith => __$ListOfStringByLocaleCopyWithImpl<_ListOfStringByLocale>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListOfStringByLocaleToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ListOfStringByLocale'))
    ..add(DiagnosticsProperty('en', en))..add(DiagnosticsProperty('fa', fa));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListOfStringByLocale&&const DeepCollectionEquality().equals(other.en, _en)&&const DeepCollectionEquality().equals(other.fa, _fa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_en),const DeepCollectionEquality().hash(_fa));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ListOfStringByLocale(en: $en, fa: $fa)';
}


}

/// @nodoc
abstract mixin class _$ListOfStringByLocaleCopyWith<$Res> implements $ListOfStringByLocaleCopyWith<$Res> {
  factory _$ListOfStringByLocaleCopyWith(_ListOfStringByLocale value, $Res Function(_ListOfStringByLocale) _then) = __$ListOfStringByLocaleCopyWithImpl;
@override @useResult
$Res call({
 List<String> en, List<String> fa
});




}
/// @nodoc
class __$ListOfStringByLocaleCopyWithImpl<$Res>
    implements _$ListOfStringByLocaleCopyWith<$Res> {
  __$ListOfStringByLocaleCopyWithImpl(this._self, this._then);

  final _ListOfStringByLocale _self;
  final $Res Function(_ListOfStringByLocale) _then;

/// Create a copy of ListOfStringByLocale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? en = null,Object? fa = null,}) {
  return _then(_ListOfStringByLocale(
en: null == en ? _self._en : en // ignore: cast_nullable_to_non_nullable
as List<String>,fa: null == fa ? _self._fa : fa // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
