// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activation_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanSnapshot {

 String get subscriptionKey; String get planName; String get networkName; PlanStatus get status; int? get quotaTotalBytes; int get quotaUsedBytes; DateTime? get expiresAt; int? get speedLimitKbps; String? get vendorName; String? get deviceCode;
/// Create a copy of PlanSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSnapshotCopyWith<PlanSnapshot> get copyWith => _$PlanSnapshotCopyWithImpl<PlanSnapshot>(this as PlanSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlanSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSnapshot&&(identical(other.subscriptionKey, _this.subscriptionKey) || other.subscriptionKey == _this.subscriptionKey)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.networkName, _this.networkName) || other.networkName == _this.networkName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.quotaTotalBytes, _this.quotaTotalBytes) || other.quotaTotalBytes == _this.quotaTotalBytes)&&(identical(other.quotaUsedBytes, _this.quotaUsedBytes) || other.quotaUsedBytes == _this.quotaUsedBytes)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.speedLimitKbps, _this.speedLimitKbps) || other.speedLimitKbps == _this.speedLimitKbps)&&(identical(other.vendorName, _this.vendorName) || other.vendorName == _this.vendorName)&&(identical(other.deviceCode, _this.deviceCode) || other.deviceCode == _this.deviceCode));
}


@override
int get hashCode {
  final _this = this as PlanSnapshot;
  return Object.hash(runtimeType,_this.subscriptionKey,_this.planName,_this.networkName,_this.status,_this.quotaTotalBytes,_this.quotaUsedBytes,_this.expiresAt,_this.speedLimitKbps,_this.vendorName,_this.deviceCode);
}



}

/// @nodoc
abstract mixin class $PlanSnapshotCopyWith<$Res>  {
  factory $PlanSnapshotCopyWith(PlanSnapshot value, $Res Function(PlanSnapshot) _then) = _$PlanSnapshotCopyWithImpl;
@useResult
$Res call({
 String subscriptionKey, String planName, String networkName, PlanStatus status, int? quotaTotalBytes, int quotaUsedBytes, DateTime? expiresAt, int? speedLimitKbps, String? vendorName, String? deviceCode
});




}
/// @nodoc
class _$PlanSnapshotCopyWithImpl<$Res>
    implements $PlanSnapshotCopyWith<$Res> {
  _$PlanSnapshotCopyWithImpl(this._self, this._then);

  final PlanSnapshot _self;
  final $Res Function(PlanSnapshot) _then;

/// Create a copy of PlanSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subscriptionKey = null,Object? planName = null,Object? networkName = null,Object? status = null,Object? quotaTotalBytes = freezed,Object? quotaUsedBytes = null,Object? expiresAt = freezed,Object? speedLimitKbps = freezed,Object? vendorName = freezed,Object? deviceCode = freezed,}) {
  return _then(PlanSnapshot(
subscriptionKey: null == subscriptionKey ? _self.subscriptionKey : subscriptionKey // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,networkName: null == networkName ? _self.networkName : networkName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlanStatus,quotaTotalBytes: freezed == quotaTotalBytes ? _self.quotaTotalBytes : quotaTotalBytes // ignore: cast_nullable_to_non_nullable
as int?,quotaUsedBytes: null == quotaUsedBytes ? _self.quotaUsedBytes : quotaUsedBytes // ignore: cast_nullable_to_non_nullable
as int,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,speedLimitKbps: freezed == speedLimitKbps ? _self.speedLimitKbps : speedLimitKbps // ignore: cast_nullable_to_non_nullable
as int?,vendorName: freezed == vendorName ? _self.vendorName : vendorName // ignore: cast_nullable_to_non_nullable
as String?,deviceCode: freezed == deviceCode ? _self.deviceCode : deviceCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanSnapshot].
extension PlanSnapshotPatterns on PlanSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _PlanSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _PlanSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String subscriptionKey,  String planName,  String networkName,  PlanStatus status,  int? quotaTotalBytes,  int quotaUsedBytes,  DateTime? expiresAt,  int? speedLimitKbps,  String? vendorName,  String? deviceCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanSnapshot() when $default != null:
return $default(_that.subscriptionKey,_that.planName,_that.networkName,_that.status,_that.quotaTotalBytes,_that.quotaUsedBytes,_that.expiresAt,_that.speedLimitKbps,_that.vendorName,_that.deviceCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String subscriptionKey,  String planName,  String networkName,  PlanStatus status,  int? quotaTotalBytes,  int quotaUsedBytes,  DateTime? expiresAt,  int? speedLimitKbps,  String? vendorName,  String? deviceCode)  $default,) {final _that = this;
switch (_that) {
case _PlanSnapshot():
return $default(_that.subscriptionKey,_that.planName,_that.networkName,_that.status,_that.quotaTotalBytes,_that.quotaUsedBytes,_that.expiresAt,_that.speedLimitKbps,_that.vendorName,_that.deviceCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String subscriptionKey,  String planName,  String networkName,  PlanStatus status,  int? quotaTotalBytes,  int quotaUsedBytes,  DateTime? expiresAt,  int? speedLimitKbps,  String? vendorName,  String? deviceCode)?  $default,) {final _that = this;
switch (_that) {
case _PlanSnapshot() when $default != null:
return $default(_that.subscriptionKey,_that.planName,_that.networkName,_that.status,_that.quotaTotalBytes,_that.quotaUsedBytes,_that.expiresAt,_that.speedLimitKbps,_that.vendorName,_that.deviceCode);case _:
  return null;

}
}

}

/// @nodoc


class _PlanSnapshot extends PlanSnapshot {
  const _PlanSnapshot({required this.subscriptionKey, required this.planName, required this.networkName, required this.status, required this.quotaTotalBytes, required this.quotaUsedBytes, required this.expiresAt, required this.speedLimitKbps, this.vendorName, this.deviceCode}): super._();
  

@override final  String subscriptionKey;
@override final  String planName;
@override final  String networkName;
@override final  PlanStatus status;
@override final  int? quotaTotalBytes;
@override final  int quotaUsedBytes;
@override final  DateTime? expiresAt;
@override final  int? speedLimitKbps;
@override final  String? vendorName;
@override final  String? deviceCode;

/// Create a copy of PlanSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanSnapshotCopyWith<_PlanSnapshot> get copyWith => __$PlanSnapshotCopyWithImpl<_PlanSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanSnapshot&&(identical(other.subscriptionKey, subscriptionKey) || other.subscriptionKey == subscriptionKey)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.networkName, networkName) || other.networkName == networkName)&&(identical(other.status, status) || other.status == status)&&(identical(other.quotaTotalBytes, quotaTotalBytes) || other.quotaTotalBytes == quotaTotalBytes)&&(identical(other.quotaUsedBytes, quotaUsedBytes) || other.quotaUsedBytes == quotaUsedBytes)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.speedLimitKbps, speedLimitKbps) || other.speedLimitKbps == speedLimitKbps)&&(identical(other.vendorName, vendorName) || other.vendorName == vendorName)&&(identical(other.deviceCode, deviceCode) || other.deviceCode == deviceCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,subscriptionKey,planName,networkName,status,quotaTotalBytes,quotaUsedBytes,expiresAt,speedLimitKbps,vendorName,deviceCode);
}



}

/// @nodoc
abstract mixin class _$PlanSnapshotCopyWith<$Res> implements $PlanSnapshotCopyWith<$Res> {
  factory _$PlanSnapshotCopyWith(_PlanSnapshot value, $Res Function(_PlanSnapshot) _then) = __$PlanSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String subscriptionKey, String planName, String networkName, PlanStatus status, int? quotaTotalBytes, int quotaUsedBytes, DateTime? expiresAt, int? speedLimitKbps, String? vendorName, String? deviceCode
});




}
/// @nodoc
class __$PlanSnapshotCopyWithImpl<$Res>
    implements _$PlanSnapshotCopyWith<$Res> {
  __$PlanSnapshotCopyWithImpl(this._self, this._then);

  final _PlanSnapshot _self;
  final $Res Function(_PlanSnapshot) _then;

/// Create a copy of PlanSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subscriptionKey = null,Object? planName = null,Object? networkName = null,Object? status = null,Object? quotaTotalBytes = freezed,Object? quotaUsedBytes = null,Object? expiresAt = freezed,Object? speedLimitKbps = freezed,Object? vendorName = freezed,Object? deviceCode = freezed,}) {
  return _then(_PlanSnapshot(
subscriptionKey: null == subscriptionKey ? _self.subscriptionKey : subscriptionKey // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,networkName: null == networkName ? _self.networkName : networkName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlanStatus,quotaTotalBytes: freezed == quotaTotalBytes ? _self.quotaTotalBytes : quotaTotalBytes // ignore: cast_nullable_to_non_nullable
as int?,quotaUsedBytes: null == quotaUsedBytes ? _self.quotaUsedBytes : quotaUsedBytes // ignore: cast_nullable_to_non_nullable
as int,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,speedLimitKbps: freezed == speedLimitKbps ? _self.speedLimitKbps : speedLimitKbps // ignore: cast_nullable_to_non_nullable
as int?,vendorName: freezed == vendorName ? _self.vendorName : vendorName // ignore: cast_nullable_to_non_nullable
as String?,deviceCode: freezed == deviceCode ? _self.deviceCode : deviceCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$LicenseSession {

 String get userId; String get sessionId; String get ticket; DateTime get ticketExpiresAt; String get activeKey; List<PlanSnapshot> get plans;
/// Create a copy of LicenseSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LicenseSessionCopyWith<LicenseSession> get copyWith => _$LicenseSessionCopyWithImpl<LicenseSession>(this as LicenseSession, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LicenseSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LicenseSession&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.ticket, _this.ticket) || other.ticket == _this.ticket)&&(identical(other.ticketExpiresAt, _this.ticketExpiresAt) || other.ticketExpiresAt == _this.ticketExpiresAt)&&(identical(other.activeKey, _this.activeKey) || other.activeKey == _this.activeKey)&&const DeepCollectionEquality().equals(other.plans, _this.plans));
}


@override
int get hashCode {
  final _this = this as LicenseSession;
  return Object.hash(runtimeType,_this.userId,_this.sessionId,_this.ticket,_this.ticketExpiresAt,_this.activeKey,const DeepCollectionEquality().hash(_this.plans));
}



}

/// @nodoc
abstract mixin class $LicenseSessionCopyWith<$Res>  {
  factory $LicenseSessionCopyWith(LicenseSession value, $Res Function(LicenseSession) _then) = _$LicenseSessionCopyWithImpl;
@useResult
$Res call({
 String userId, String sessionId, String ticket, DateTime ticketExpiresAt, String activeKey, List<PlanSnapshot> plans
});




}
/// @nodoc
class _$LicenseSessionCopyWithImpl<$Res>
    implements $LicenseSessionCopyWith<$Res> {
  _$LicenseSessionCopyWithImpl(this._self, this._then);

  final LicenseSession _self;
  final $Res Function(LicenseSession) _then;

/// Create a copy of LicenseSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? sessionId = null,Object? ticket = null,Object? ticketExpiresAt = null,Object? activeKey = null,Object? plans = null,}) {
  return _then(LicenseSession(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,ticket: null == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as String,ticketExpiresAt: null == ticketExpiresAt ? _self.ticketExpiresAt : ticketExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,activeKey: null == activeKey ? _self.activeKey : activeKey // ignore: cast_nullable_to_non_nullable
as String,plans: null == plans ? _self.plans : plans // ignore: cast_nullable_to_non_nullable
as List<PlanSnapshot>,
  ));
}

}


/// Adds pattern-matching-related methods to [LicenseSession].
extension LicenseSessionPatterns on LicenseSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LicenseSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LicenseSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LicenseSession value)  $default,){
final _that = this;
switch (_that) {
case _LicenseSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LicenseSession value)?  $default,){
final _that = this;
switch (_that) {
case _LicenseSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String sessionId,  String ticket,  DateTime ticketExpiresAt,  String activeKey,  List<PlanSnapshot> plans)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LicenseSession() when $default != null:
return $default(_that.userId,_that.sessionId,_that.ticket,_that.ticketExpiresAt,_that.activeKey,_that.plans);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String sessionId,  String ticket,  DateTime ticketExpiresAt,  String activeKey,  List<PlanSnapshot> plans)  $default,) {final _that = this;
switch (_that) {
case _LicenseSession():
return $default(_that.userId,_that.sessionId,_that.ticket,_that.ticketExpiresAt,_that.activeKey,_that.plans);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String sessionId,  String ticket,  DateTime ticketExpiresAt,  String activeKey,  List<PlanSnapshot> plans)?  $default,) {final _that = this;
switch (_that) {
case _LicenseSession() when $default != null:
return $default(_that.userId,_that.sessionId,_that.ticket,_that.ticketExpiresAt,_that.activeKey,_that.plans);case _:
  return null;

}
}

}

/// @nodoc


class _LicenseSession extends LicenseSession {
  const _LicenseSession({required this.userId, required this.sessionId, required this.ticket, required this.ticketExpiresAt, required this.activeKey, required  List<PlanSnapshot> plans}): _plans = plans,super._();
  

@override final  String userId;
@override final  String sessionId;
@override final  String ticket;
@override final  DateTime ticketExpiresAt;
@override final  String activeKey;
 final  List<PlanSnapshot> _plans;
@override List<PlanSnapshot> get plans {
  if (_plans is EqualUnmodifiableListView) return _plans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plans);
}


/// Create a copy of LicenseSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LicenseSessionCopyWith<_LicenseSession> get copyWith => __$LicenseSessionCopyWithImpl<_LicenseSession>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LicenseSession&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.ticket, ticket) || other.ticket == ticket)&&(identical(other.ticketExpiresAt, ticketExpiresAt) || other.ticketExpiresAt == ticketExpiresAt)&&(identical(other.activeKey, activeKey) || other.activeKey == activeKey)&&const DeepCollectionEquality().equals(other.plans, _plans));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,sessionId,ticket,ticketExpiresAt,activeKey,const DeepCollectionEquality().hash(_plans));
}



}

/// @nodoc
abstract mixin class _$LicenseSessionCopyWith<$Res> implements $LicenseSessionCopyWith<$Res> {
  factory _$LicenseSessionCopyWith(_LicenseSession value, $Res Function(_LicenseSession) _then) = __$LicenseSessionCopyWithImpl;
@override @useResult
$Res call({
 String userId, String sessionId, String ticket, DateTime ticketExpiresAt, String activeKey, List<PlanSnapshot> plans
});




}
/// @nodoc
class __$LicenseSessionCopyWithImpl<$Res>
    implements _$LicenseSessionCopyWith<$Res> {
  __$LicenseSessionCopyWithImpl(this._self, this._then);

  final _LicenseSession _self;
  final $Res Function(_LicenseSession) _then;

/// Create a copy of LicenseSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? sessionId = null,Object? ticket = null,Object? ticketExpiresAt = null,Object? activeKey = null,Object? plans = null,}) {
  return _then(_LicenseSession(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,ticket: null == ticket ? _self.ticket : ticket // ignore: cast_nullable_to_non_nullable
as String,ticketExpiresAt: null == ticketExpiresAt ? _self.ticketExpiresAt : ticketExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,activeKey: null == activeKey ? _self.activeKey : activeKey // ignore: cast_nullable_to_non_nullable
as String,plans: null == plans ? _self._plans : plans // ignore: cast_nullable_to_non_nullable
as List<PlanSnapshot>,
  ));
}


}

// dart format on
