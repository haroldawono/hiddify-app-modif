// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'per_app_proxy_backup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PerAppProxyBackup {

 PerAppProxyBackupMode get include; PerAppProxyBackupMode get exclude;
/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerAppProxyBackupCopyWith<PerAppProxyBackup> get copyWith => _$PerAppProxyBackupCopyWithImpl<PerAppProxyBackup>(this as PerAppProxyBackup, _$identity);

  /// Serializes this PerAppProxyBackup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PerAppProxyBackup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PerAppProxyBackup&&(identical(other.include, _this.include) || other.include == _this.include)&&(identical(other.exclude, _this.exclude) || other.exclude == _this.exclude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PerAppProxyBackup;
  return Object.hash(runtimeType,_this.include,_this.exclude);
}

@override
String toString() {
  final _this = this as PerAppProxyBackup;
  return 'PerAppProxyBackup(include: ${_this.include}, exclude: ${_this.exclude})';
}


}

/// @nodoc
abstract mixin class $PerAppProxyBackupCopyWith<$Res>  {
  factory $PerAppProxyBackupCopyWith(PerAppProxyBackup value, $Res Function(PerAppProxyBackup) _then) = _$PerAppProxyBackupCopyWithImpl;
@useResult
$Res call({
 PerAppProxyBackupMode include, PerAppProxyBackupMode exclude
});


$PerAppProxyBackupModeCopyWith<$Res> get include;$PerAppProxyBackupModeCopyWith<$Res> get exclude;

}
/// @nodoc
class _$PerAppProxyBackupCopyWithImpl<$Res>
    implements $PerAppProxyBackupCopyWith<$Res> {
  _$PerAppProxyBackupCopyWithImpl(this._self, this._then);

  final PerAppProxyBackup _self;
  final $Res Function(PerAppProxyBackup) _then;

/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? include = null,Object? exclude = null,}) {
  return _then(PerAppProxyBackup(
include: null == include ? _self.include : include // ignore: cast_nullable_to_non_nullable
as PerAppProxyBackupMode,exclude: null == exclude ? _self.exclude : exclude // ignore: cast_nullable_to_non_nullable
as PerAppProxyBackupMode,
  ));
}
/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PerAppProxyBackupModeCopyWith<$Res> get include {
  
  return $PerAppProxyBackupModeCopyWith<$Res>(_self.include, (value) {
    return _then(_self.copyWith(include: value));
  });
}/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PerAppProxyBackupModeCopyWith<$Res> get exclude {
  
  return $PerAppProxyBackupModeCopyWith<$Res>(_self.exclude, (value) {
    return _then(_self.copyWith(exclude: value));
  });
}
}


/// Adds pattern-matching-related methods to [PerAppProxyBackup].
extension PerAppProxyBackupPatterns on PerAppProxyBackup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PerAppProxyBackup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PerAppProxyBackup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PerAppProxyBackup value)  $default,){
final _that = this;
switch (_that) {
case _PerAppProxyBackup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PerAppProxyBackup value)?  $default,){
final _that = this;
switch (_that) {
case _PerAppProxyBackup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PerAppProxyBackupMode include,  PerAppProxyBackupMode exclude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PerAppProxyBackup() when $default != null:
return $default(_that.include,_that.exclude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PerAppProxyBackupMode include,  PerAppProxyBackupMode exclude)  $default,) {final _that = this;
switch (_that) {
case _PerAppProxyBackup():
return $default(_that.include,_that.exclude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PerAppProxyBackupMode include,  PerAppProxyBackupMode exclude)?  $default,) {final _that = this;
switch (_that) {
case _PerAppProxyBackup() when $default != null:
return $default(_that.include,_that.exclude);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PerAppProxyBackup implements PerAppProxyBackup {
  const _PerAppProxyBackup({this.include = const PerAppProxyBackupMode(), this.exclude = const PerAppProxyBackupMode()});
  factory _PerAppProxyBackup.fromJson(Map<String, dynamic> json) => _$PerAppProxyBackupFromJson(json);

@override@JsonKey() final  PerAppProxyBackupMode include;
@override@JsonKey() final  PerAppProxyBackupMode exclude;

/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerAppProxyBackupCopyWith<_PerAppProxyBackup> get copyWith => __$PerAppProxyBackupCopyWithImpl<_PerAppProxyBackup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PerAppProxyBackupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PerAppProxyBackup&&(identical(other.include, include) || other.include == include)&&(identical(other.exclude, exclude) || other.exclude == exclude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,include,exclude);
}

@override
String toString() {
    return 'PerAppProxyBackup(include: $include, exclude: $exclude)';
}


}

/// @nodoc
abstract mixin class _$PerAppProxyBackupCopyWith<$Res> implements $PerAppProxyBackupCopyWith<$Res> {
  factory _$PerAppProxyBackupCopyWith(_PerAppProxyBackup value, $Res Function(_PerAppProxyBackup) _then) = __$PerAppProxyBackupCopyWithImpl;
@override @useResult
$Res call({
 PerAppProxyBackupMode include, PerAppProxyBackupMode exclude
});


@override $PerAppProxyBackupModeCopyWith<$Res> get include;@override $PerAppProxyBackupModeCopyWith<$Res> get exclude;

}
/// @nodoc
class __$PerAppProxyBackupCopyWithImpl<$Res>
    implements _$PerAppProxyBackupCopyWith<$Res> {
  __$PerAppProxyBackupCopyWithImpl(this._self, this._then);

  final _PerAppProxyBackup _self;
  final $Res Function(_PerAppProxyBackup) _then;

/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? include = null,Object? exclude = null,}) {
  return _then(_PerAppProxyBackup(
include: null == include ? _self.include : include // ignore: cast_nullable_to_non_nullable
as PerAppProxyBackupMode,exclude: null == exclude ? _self.exclude : exclude // ignore: cast_nullable_to_non_nullable
as PerAppProxyBackupMode,
  ));
}

/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PerAppProxyBackupModeCopyWith<$Res> get include {
  
  return $PerAppProxyBackupModeCopyWith<$Res>(_self.include, (value) {
    return _then(_self.copyWith(include: value));
  });
}/// Create a copy of PerAppProxyBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PerAppProxyBackupModeCopyWith<$Res> get exclude {
  
  return $PerAppProxyBackupModeCopyWith<$Res>(_self.exclude, (value) {
    return _then(_self.copyWith(exclude: value));
  });
}
}


/// @nodoc
mixin _$PerAppProxyBackupMode {

 List<String> get selected; List<String> get deselected;
/// Create a copy of PerAppProxyBackupMode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerAppProxyBackupModeCopyWith<PerAppProxyBackupMode> get copyWith => _$PerAppProxyBackupModeCopyWithImpl<PerAppProxyBackupMode>(this as PerAppProxyBackupMode, _$identity);

  /// Serializes this PerAppProxyBackupMode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PerAppProxyBackupMode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PerAppProxyBackupMode&&const DeepCollectionEquality().equals(other.selected, _this.selected)&&const DeepCollectionEquality().equals(other.deselected, _this.deselected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PerAppProxyBackupMode;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.selected),const DeepCollectionEquality().hash(_this.deselected));
}

@override
String toString() {
  final _this = this as PerAppProxyBackupMode;
  return 'PerAppProxyBackupMode(selected: ${_this.selected}, deselected: ${_this.deselected})';
}


}

/// @nodoc
abstract mixin class $PerAppProxyBackupModeCopyWith<$Res>  {
  factory $PerAppProxyBackupModeCopyWith(PerAppProxyBackupMode value, $Res Function(PerAppProxyBackupMode) _then) = _$PerAppProxyBackupModeCopyWithImpl;
@useResult
$Res call({
 List<String> selected, List<String> deselected
});




}
/// @nodoc
class _$PerAppProxyBackupModeCopyWithImpl<$Res>
    implements $PerAppProxyBackupModeCopyWith<$Res> {
  _$PerAppProxyBackupModeCopyWithImpl(this._self, this._then);

  final PerAppProxyBackupMode _self;
  final $Res Function(PerAppProxyBackupMode) _then;

/// Create a copy of PerAppProxyBackupMode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selected = null,Object? deselected = null,}) {
  return _then(PerAppProxyBackupMode(
selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as List<String>,deselected: null == deselected ? _self.deselected : deselected // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PerAppProxyBackupMode].
extension PerAppProxyBackupModePatterns on PerAppProxyBackupMode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PerAppProxyBackupMode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PerAppProxyBackupMode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PerAppProxyBackupMode value)  $default,){
final _that = this;
switch (_that) {
case _PerAppProxyBackupMode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PerAppProxyBackupMode value)?  $default,){
final _that = this;
switch (_that) {
case _PerAppProxyBackupMode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> selected,  List<String> deselected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PerAppProxyBackupMode() when $default != null:
return $default(_that.selected,_that.deselected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> selected,  List<String> deselected)  $default,) {final _that = this;
switch (_that) {
case _PerAppProxyBackupMode():
return $default(_that.selected,_that.deselected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> selected,  List<String> deselected)?  $default,) {final _that = this;
switch (_that) {
case _PerAppProxyBackupMode() when $default != null:
return $default(_that.selected,_that.deselected);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PerAppProxyBackupMode implements PerAppProxyBackupMode {
  const _PerAppProxyBackupMode({ List<String> selected = const [],  List<String> deselected = const []}): _selected = selected,_deselected = deselected;
  factory _PerAppProxyBackupMode.fromJson(Map<String, dynamic> json) => _$PerAppProxyBackupModeFromJson(json);

 final  List<String> _selected;
@override@JsonKey() List<String> get selected {
  if (_selected is EqualUnmodifiableListView) return _selected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_selected);
}

 final  List<String> _deselected;
@override@JsonKey() List<String> get deselected {
  if (_deselected is EqualUnmodifiableListView) return _deselected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deselected);
}


/// Create a copy of PerAppProxyBackupMode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerAppProxyBackupModeCopyWith<_PerAppProxyBackupMode> get copyWith => __$PerAppProxyBackupModeCopyWithImpl<_PerAppProxyBackupMode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PerAppProxyBackupModeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PerAppProxyBackupMode&&const DeepCollectionEquality().equals(other.selected, _selected)&&const DeepCollectionEquality().equals(other.deselected, _deselected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_selected),const DeepCollectionEquality().hash(_deselected));
}

@override
String toString() {
    return 'PerAppProxyBackupMode(selected: $selected, deselected: $deselected)';
}


}

/// @nodoc
abstract mixin class _$PerAppProxyBackupModeCopyWith<$Res> implements $PerAppProxyBackupModeCopyWith<$Res> {
  factory _$PerAppProxyBackupModeCopyWith(_PerAppProxyBackupMode value, $Res Function(_PerAppProxyBackupMode) _then) = __$PerAppProxyBackupModeCopyWithImpl;
@override @useResult
$Res call({
 List<String> selected, List<String> deselected
});




}
/// @nodoc
class __$PerAppProxyBackupModeCopyWithImpl<$Res>
    implements _$PerAppProxyBackupModeCopyWith<$Res> {
  __$PerAppProxyBackupModeCopyWithImpl(this._self, this._then);

  final _PerAppProxyBackupMode _self;
  final $Res Function(_PerAppProxyBackupMode) _then;

/// Create a copy of PerAppProxyBackupMode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selected = null,Object? deselected = null,}) {
  return _then(_PerAppProxyBackupMode(
selected: null == selected ? _self._selected : selected // ignore: cast_nullable_to_non_nullable
as List<String>,deselected: null == deselected ? _self._deselected : deselected // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
