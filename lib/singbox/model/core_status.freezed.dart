// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'core_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CoreStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus()';
}


}

/// @nodoc
class $CoreStatusCopyWith<$Res>  {
$CoreStatusCopyWith(CoreStatus _, $Res Function(CoreStatus) __);
}


/// Adds pattern-matching-related methods to [CoreStatus].
extension CoreStatusPatterns on CoreStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CoreStopped value)?  stopped,TResult Function( CoreStarting value)?  starting,TResult Function( CoreWaiting value)?  waiting,TResult Function( CoreNoAvailableProxies value)?  noAvailableProxies,TResult Function( CoreStarted value)?  started,TResult Function( CoreStopping value)?  stopping,TResult Function( CoreHotReloading value)?  hotReloading,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CoreStopped() when stopped != null:
return stopped(_that);case CoreStarting() when starting != null:
return starting(_that);case CoreWaiting() when waiting != null:
return waiting(_that);case CoreNoAvailableProxies() when noAvailableProxies != null:
return noAvailableProxies(_that);case CoreStarted() when started != null:
return started(_that);case CoreStopping() when stopping != null:
return stopping(_that);case CoreHotReloading() when hotReloading != null:
return hotReloading(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CoreStopped value)  stopped,required TResult Function( CoreStarting value)  starting,required TResult Function( CoreWaiting value)  waiting,required TResult Function( CoreNoAvailableProxies value)  noAvailableProxies,required TResult Function( CoreStarted value)  started,required TResult Function( CoreStopping value)  stopping,required TResult Function( CoreHotReloading value)  hotReloading,}){
final _that = this;
switch (_that) {
case CoreStopped():
return stopped(_that);case CoreStarting():
return starting(_that);case CoreWaiting():
return waiting(_that);case CoreNoAvailableProxies():
return noAvailableProxies(_that);case CoreStarted():
return started(_that);case CoreStopping():
return stopping(_that);case CoreHotReloading():
return hotReloading(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CoreStopped value)?  stopped,TResult? Function( CoreStarting value)?  starting,TResult? Function( CoreWaiting value)?  waiting,TResult? Function( CoreNoAvailableProxies value)?  noAvailableProxies,TResult? Function( CoreStarted value)?  started,TResult? Function( CoreStopping value)?  stopping,TResult? Function( CoreHotReloading value)?  hotReloading,}){
final _that = this;
switch (_that) {
case CoreStopped() when stopped != null:
return stopped(_that);case CoreStarting() when starting != null:
return starting(_that);case CoreWaiting() when waiting != null:
return waiting(_that);case CoreNoAvailableProxies() when noAvailableProxies != null:
return noAvailableProxies(_that);case CoreStarted() when started != null:
return started(_that);case CoreStopping() when stopping != null:
return stopping(_that);case CoreHotReloading() when hotReloading != null:
return hotReloading(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( CoreAlert? alert,  String? message)?  stopped,TResult Function()?  starting,TResult Function()?  waiting,TResult Function()?  noAvailableProxies,TResult Function()?  started,TResult Function()?  stopping,TResult Function()?  hotReloading,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CoreStopped() when stopped != null:
return stopped(_that.alert,_that.message);case CoreStarting() when starting != null:
return starting();case CoreWaiting() when waiting != null:
return waiting();case CoreNoAvailableProxies() when noAvailableProxies != null:
return noAvailableProxies();case CoreStarted() when started != null:
return started();case CoreStopping() when stopping != null:
return stopping();case CoreHotReloading() when hotReloading != null:
return hotReloading();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( CoreAlert? alert,  String? message)  stopped,required TResult Function()  starting,required TResult Function()  waiting,required TResult Function()  noAvailableProxies,required TResult Function()  started,required TResult Function()  stopping,required TResult Function()  hotReloading,}) {final _that = this;
switch (_that) {
case CoreStopped():
return stopped(_that.alert,_that.message);case CoreStarting():
return starting();case CoreWaiting():
return waiting();case CoreNoAvailableProxies():
return noAvailableProxies();case CoreStarted():
return started();case CoreStopping():
return stopping();case CoreHotReloading():
return hotReloading();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( CoreAlert? alert,  String? message)?  stopped,TResult? Function()?  starting,TResult? Function()?  waiting,TResult? Function()?  noAvailableProxies,TResult? Function()?  started,TResult? Function()?  stopping,TResult? Function()?  hotReloading,}) {final _that = this;
switch (_that) {
case CoreStopped() when stopped != null:
return stopped(_that.alert,_that.message);case CoreStarting() when starting != null:
return starting();case CoreWaiting() when waiting != null:
return waiting();case CoreNoAvailableProxies() when noAvailableProxies != null:
return noAvailableProxies();case CoreStarted() when started != null:
return started();case CoreStopping() when stopping != null:
return stopping();case CoreHotReloading() when hotReloading != null:
return hotReloading();case _:
  return null;

}
}

}

/// @nodoc


class CoreStopped extends CoreStatus {
  const CoreStopped({this.alert, this.message}): super._();
  

 final  CoreAlert? alert;
 final  String? message;

/// Create a copy of CoreStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoreStoppedCopyWith<CoreStopped> get copyWith => _$CoreStoppedCopyWithImpl<CoreStopped>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreStopped&&(identical(other.alert, alert) || other.alert == alert)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,alert,message);
}

@override
String toString() {
    return 'CoreStatus.stopped(alert: $alert, message: $message)';
}


}

/// @nodoc
abstract mixin class $CoreStoppedCopyWith<$Res> implements $CoreStatusCopyWith<$Res> {
  factory $CoreStoppedCopyWith(CoreStopped value, $Res Function(CoreStopped) _then) = _$CoreStoppedCopyWithImpl;
@useResult
$Res call({
 CoreAlert? alert, String? message
});




}
/// @nodoc
class _$CoreStoppedCopyWithImpl<$Res>
    implements $CoreStoppedCopyWith<$Res> {
  _$CoreStoppedCopyWithImpl(this._self, this._then);

  final CoreStopped _self;
  final $Res Function(CoreStopped) _then;

/// Create a copy of CoreStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? alert = freezed,Object? message = freezed,}) {
  return _then(CoreStopped(
alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as CoreAlert?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CoreStarting extends CoreStatus {
  const CoreStarting(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreStarting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus.starting()';
}


}




/// @nodoc


class CoreWaiting extends CoreStatus {
  const CoreWaiting(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreWaiting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus.waiting()';
}


}




/// @nodoc


class CoreNoAvailableProxies extends CoreStatus {
  const CoreNoAvailableProxies(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreNoAvailableProxies);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus.noAvailableProxies()';
}


}




/// @nodoc


class CoreStarted extends CoreStatus {
  const CoreStarted(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus.started()';
}


}




/// @nodoc


class CoreStopping extends CoreStatus {
  const CoreStopping(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreStopping);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus.stopping()';
}


}




/// @nodoc


class CoreHotReloading extends CoreStatus {
  const CoreHotReloading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CoreHotReloading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CoreStatus.hotReloading()';
}


}




// dart format on
