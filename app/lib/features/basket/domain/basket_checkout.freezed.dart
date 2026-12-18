// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'basket_checkout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BasketCheckout {

 String? get address; double? get latitude; double? get longitude; DateTime? get windowStart; DateTime? get windowEnd; bool get pricesIncludeVat; int get maxActiveOrders; int get activeOrders; int get maxUnits; Map<String, int> get availableByListing; bool get signedIn;
/// Create a copy of BasketCheckout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BasketCheckoutCopyWith<BasketCheckout> get copyWith => _$BasketCheckoutCopyWithImpl<BasketCheckout>(this as BasketCheckout, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BasketCheckout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BasketCheckout&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.windowStart, _this.windowStart) || other.windowStart == _this.windowStart)&&(identical(other.windowEnd, _this.windowEnd) || other.windowEnd == _this.windowEnd)&&(identical(other.pricesIncludeVat, _this.pricesIncludeVat) || other.pricesIncludeVat == _this.pricesIncludeVat)&&(identical(other.maxActiveOrders, _this.maxActiveOrders) || other.maxActiveOrders == _this.maxActiveOrders)&&(identical(other.activeOrders, _this.activeOrders) || other.activeOrders == _this.activeOrders)&&(identical(other.maxUnits, _this.maxUnits) || other.maxUnits == _this.maxUnits)&&const DeepCollectionEquality().equals(other.availableByListing, _this.availableByListing)&&(identical(other.signedIn, _this.signedIn) || other.signedIn == _this.signedIn));
}


@override
int get hashCode {
  final _this = this as BasketCheckout;
  return Object.hash(runtimeType,_this.address,_this.latitude,_this.longitude,_this.windowStart,_this.windowEnd,_this.pricesIncludeVat,_this.maxActiveOrders,_this.activeOrders,_this.maxUnits,const DeepCollectionEquality().hash(_this.availableByListing),_this.signedIn);
}



}

/// @nodoc
abstract mixin class $BasketCheckoutCopyWith<$Res>  {
  factory $BasketCheckoutCopyWith(BasketCheckout value, $Res Function(BasketCheckout) _then) = _$BasketCheckoutCopyWithImpl;
@useResult
$Res call({
 String? address, double? latitude, double? longitude, DateTime? windowStart, DateTime? windowEnd, bool pricesIncludeVat, int maxActiveOrders, int activeOrders, int maxUnits, Map<String, int> availableByListing, bool signedIn
});




}
/// @nodoc
class _$BasketCheckoutCopyWithImpl<$Res>
    implements $BasketCheckoutCopyWith<$Res> {
  _$BasketCheckoutCopyWithImpl(this._self, this._then);

  final BasketCheckout _self;
  final $Res Function(BasketCheckout) _then;

/// Create a copy of BasketCheckout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? address = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? windowStart = freezed,Object? windowEnd = freezed,Object? pricesIncludeVat = null,Object? maxActiveOrders = null,Object? activeOrders = null,Object? maxUnits = null,Object? availableByListing = null,Object? signedIn = null,}) {
  return _then(BasketCheckout(
address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,windowStart: freezed == windowStart ? _self.windowStart : windowStart // ignore: cast_nullable_to_non_nullable
as DateTime?,windowEnd: freezed == windowEnd ? _self.windowEnd : windowEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,pricesIncludeVat: null == pricesIncludeVat ? _self.pricesIncludeVat : pricesIncludeVat // ignore: cast_nullable_to_non_nullable
as bool,maxActiveOrders: null == maxActiveOrders ? _self.maxActiveOrders : maxActiveOrders // ignore: cast_nullable_to_non_nullable
as int,activeOrders: null == activeOrders ? _self.activeOrders : activeOrders // ignore: cast_nullable_to_non_nullable
as int,maxUnits: null == maxUnits ? _self.maxUnits : maxUnits // ignore: cast_nullable_to_non_nullable
as int,availableByListing: null == availableByListing ? _self.availableByListing : availableByListing // ignore: cast_nullable_to_non_nullable
as Map<String, int>,signedIn: null == signedIn ? _self.signedIn : signedIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BasketCheckout].
extension BasketCheckoutPatterns on BasketCheckout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BasketCheckout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BasketCheckout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BasketCheckout value)  $default,){
final _that = this;
switch (_that) {
case _BasketCheckout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BasketCheckout value)?  $default,){
final _that = this;
switch (_that) {
case _BasketCheckout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? address,  double? latitude,  double? longitude,  DateTime? windowStart,  DateTime? windowEnd,  bool pricesIncludeVat,  int maxActiveOrders,  int activeOrders,  int maxUnits,  Map<String, int> availableByListing,  bool signedIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BasketCheckout() when $default != null:
return $default(_that.address,_that.latitude,_that.longitude,_that.windowStart,_that.windowEnd,_that.pricesIncludeVat,_that.maxActiveOrders,_that.activeOrders,_that.maxUnits,_that.availableByListing,_that.signedIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? address,  double? latitude,  double? longitude,  DateTime? windowStart,  DateTime? windowEnd,  bool pricesIncludeVat,  int maxActiveOrders,  int activeOrders,  int maxUnits,  Map<String, int> availableByListing,  bool signedIn)  $default,) {final _that = this;
switch (_that) {
case _BasketCheckout():
return $default(_that.address,_that.latitude,_that.longitude,_that.windowStart,_that.windowEnd,_that.pricesIncludeVat,_that.maxActiveOrders,_that.activeOrders,_that.maxUnits,_that.availableByListing,_that.signedIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? address,  double? latitude,  double? longitude,  DateTime? windowStart,  DateTime? windowEnd,  bool pricesIncludeVat,  int maxActiveOrders,  int activeOrders,  int maxUnits,  Map<String, int> availableByListing,  bool signedIn)?  $default,) {final _that = this;
switch (_that) {
case _BasketCheckout() when $default != null:
return $default(_that.address,_that.latitude,_that.longitude,_that.windowStart,_that.windowEnd,_that.pricesIncludeVat,_that.maxActiveOrders,_that.activeOrders,_that.maxUnits,_that.availableByListing,_that.signedIn);case _:
  return null;

}
}

}

/// @nodoc


class _BasketCheckout extends BasketCheckout {
  const _BasketCheckout({this.address, this.latitude, this.longitude, this.windowStart, this.windowEnd, required this.pricesIncludeVat, required this.maxActiveOrders, required this.activeOrders, required this.maxUnits, required  Map<String, int> availableByListing, required this.signedIn}): _availableByListing = availableByListing,super._();
  

@override final  String? address;
@override final  double? latitude;
@override final  double? longitude;
@override final  DateTime? windowStart;
@override final  DateTime? windowEnd;
@override final  bool pricesIncludeVat;
@override final  int maxActiveOrders;
@override final  int activeOrders;
@override final  int maxUnits;
 final  Map<String, int> _availableByListing;
@override Map<String, int> get availableByListing {
  if (_availableByListing is EqualUnmodifiableMapView) return _availableByListing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_availableByListing);
}

@override final  bool signedIn;

/// Create a copy of BasketCheckout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BasketCheckoutCopyWith<_BasketCheckout> get copyWith => __$BasketCheckoutCopyWithImpl<_BasketCheckout>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BasketCheckout&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.windowStart, windowStart) || other.windowStart == windowStart)&&(identical(other.windowEnd, windowEnd) || other.windowEnd == windowEnd)&&(identical(other.pricesIncludeVat, pricesIncludeVat) || other.pricesIncludeVat == pricesIncludeVat)&&(identical(other.maxActiveOrders, maxActiveOrders) || other.maxActiveOrders == maxActiveOrders)&&(identical(other.activeOrders, activeOrders) || other.activeOrders == activeOrders)&&(identical(other.maxUnits, maxUnits) || other.maxUnits == maxUnits)&&const DeepCollectionEquality().equals(other.availableByListing, _availableByListing)&&(identical(other.signedIn, signedIn) || other.signedIn == signedIn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,address,latitude,longitude,windowStart,windowEnd,pricesIncludeVat,maxActiveOrders,activeOrders,maxUnits,const DeepCollectionEquality().hash(_availableByListing),signedIn);
}



}

/// @nodoc
abstract mixin class _$BasketCheckoutCopyWith<$Res> implements $BasketCheckoutCopyWith<$Res> {
  factory _$BasketCheckoutCopyWith(_BasketCheckout value, $Res Function(_BasketCheckout) _then) = __$BasketCheckoutCopyWithImpl;
@override @useResult
$Res call({
 String? address, double? latitude, double? longitude, DateTime? windowStart, DateTime? windowEnd, bool pricesIncludeVat, int maxActiveOrders, int activeOrders, int maxUnits, Map<String, int> availableByListing, bool signedIn
});




}
/// @nodoc
class __$BasketCheckoutCopyWithImpl<$Res>
    implements _$BasketCheckoutCopyWith<$Res> {
  __$BasketCheckoutCopyWithImpl(this._self, this._then);

  final _BasketCheckout _self;
  final $Res Function(_BasketCheckout) _then;

/// Create a copy of BasketCheckout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? address = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? windowStart = freezed,Object? windowEnd = freezed,Object? pricesIncludeVat = null,Object? maxActiveOrders = null,Object? activeOrders = null,Object? maxUnits = null,Object? availableByListing = null,Object? signedIn = null,}) {
  return _then(_BasketCheckout(
address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,windowStart: freezed == windowStart ? _self.windowStart : windowStart // ignore: cast_nullable_to_non_nullable
as DateTime?,windowEnd: freezed == windowEnd ? _self.windowEnd : windowEnd // ignore: cast_nullable_to_non_nullable
as DateTime?,pricesIncludeVat: null == pricesIncludeVat ? _self.pricesIncludeVat : pricesIncludeVat // ignore: cast_nullable_to_non_nullable
as bool,maxActiveOrders: null == maxActiveOrders ? _self.maxActiveOrders : maxActiveOrders // ignore: cast_nullable_to_non_nullable
as int,activeOrders: null == activeOrders ? _self.activeOrders : activeOrders // ignore: cast_nullable_to_non_nullable
as int,maxUnits: null == maxUnits ? _self.maxUnits : maxUnits // ignore: cast_nullable_to_non_nullable
as int,availableByListing: null == availableByListing ? _self._availableByListing : availableByListing // ignore: cast_nullable_to_non_nullable
as Map<String, int>,signedIn: null == signedIn ? _self.signedIn : signedIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
