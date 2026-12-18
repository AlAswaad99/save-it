// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pickup_pass.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PassItem {

 String get name; int get quantity; double get lineTotal;
/// Create a copy of PassItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PassItemCopyWith<PassItem> get copyWith => _$PassItemCopyWithImpl<PassItem>(this as PassItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PassItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PassItem&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.lineTotal, _this.lineTotal) || other.lineTotal == _this.lineTotal));
}


@override
int get hashCode {
  final _this = this as PassItem;
  return Object.hash(runtimeType,_this.name,_this.quantity,_this.lineTotal);
}



}

/// @nodoc
abstract mixin class $PassItemCopyWith<$Res>  {
  factory $PassItemCopyWith(PassItem value, $Res Function(PassItem) _then) = _$PassItemCopyWithImpl;
@useResult
$Res call({
 String name, int quantity, double lineTotal
});




}
/// @nodoc
class _$PassItemCopyWithImpl<$Res>
    implements $PassItemCopyWith<$Res> {
  _$PassItemCopyWithImpl(this._self, this._then);

  final PassItem _self;
  final $Res Function(PassItem) _then;

/// Create a copy of PassItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? quantity = null,Object? lineTotal = null,}) {
  return _then(PassItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PassItem].
extension PassItemPatterns on PassItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PassItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PassItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PassItem value)  $default,){
final _that = this;
switch (_that) {
case _PassItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PassItem value)?  $default,){
final _that = this;
switch (_that) {
case _PassItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int quantity,  double lineTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PassItem() when $default != null:
return $default(_that.name,_that.quantity,_that.lineTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int quantity,  double lineTotal)  $default,) {final _that = this;
switch (_that) {
case _PassItem():
return $default(_that.name,_that.quantity,_that.lineTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int quantity,  double lineTotal)?  $default,) {final _that = this;
switch (_that) {
case _PassItem() when $default != null:
return $default(_that.name,_that.quantity,_that.lineTotal);case _:
  return null;

}
}

}

/// @nodoc


class _PassItem extends PassItem {
  const _PassItem({required this.name, required this.quantity, required this.lineTotal}): super._();
  

@override final  String name;
@override final  int quantity;
@override final  double lineTotal;

/// Create a copy of PassItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PassItemCopyWith<_PassItem> get copyWith => __$PassItemCopyWithImpl<_PassItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PassItem&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,quantity,lineTotal);
}



}

/// @nodoc
abstract mixin class _$PassItemCopyWith<$Res> implements $PassItemCopyWith<$Res> {
  factory _$PassItemCopyWith(_PassItem value, $Res Function(_PassItem) _then) = __$PassItemCopyWithImpl;
@override @useResult
$Res call({
 String name, int quantity, double lineTotal
});




}
/// @nodoc
class __$PassItemCopyWithImpl<$Res>
    implements _$PassItemCopyWith<$Res> {
  __$PassItemCopyWithImpl(this._self, this._then);

  final _PassItem _self;
  final $Res Function(_PassItem) _then;

/// Create a copy of PassItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? quantity = null,Object? lineTotal = null,}) {
  return _then(_PassItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$PickupPass {

 String get orderId; String get code; String get restaurantName; String get address; DateTime get windowStart; DateTime get windowEnd; List<PassItem> get items; double get total; bool get pricesIncludeVat; double? get latitude; double? get longitude; String get status; String? get cancelReason; DateTime? get reservedAt; String? get pickupToken;
/// Create a copy of PickupPass
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickupPassCopyWith<PickupPass> get copyWith => _$PickupPassCopyWithImpl<PickupPass>(this as PickupPass, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PickupPass;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickupPass&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.restaurantName, _this.restaurantName) || other.restaurantName == _this.restaurantName)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.windowStart, _this.windowStart) || other.windowStart == _this.windowStart)&&(identical(other.windowEnd, _this.windowEnd) || other.windowEnd == _this.windowEnd)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.pricesIncludeVat, _this.pricesIncludeVat) || other.pricesIncludeVat == _this.pricesIncludeVat)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.reservedAt, _this.reservedAt) || other.reservedAt == _this.reservedAt)&&(identical(other.pickupToken, _this.pickupToken) || other.pickupToken == _this.pickupToken));
}


@override
int get hashCode {
  final _this = this as PickupPass;
  return Object.hash(runtimeType,_this.orderId,_this.code,_this.restaurantName,_this.address,_this.windowStart,_this.windowEnd,const DeepCollectionEquality().hash(_this.items),_this.total,_this.pricesIncludeVat,_this.latitude,_this.longitude,_this.status,_this.cancelReason,_this.reservedAt,_this.pickupToken);
}



}

/// @nodoc
abstract mixin class $PickupPassCopyWith<$Res>  {
  factory $PickupPassCopyWith(PickupPass value, $Res Function(PickupPass) _then) = _$PickupPassCopyWithImpl;
@useResult
$Res call({
 String orderId, String code, String restaurantName, String address, DateTime windowStart, DateTime windowEnd, List<PassItem> items, double total, bool pricesIncludeVat, double? latitude, double? longitude, String status, String? cancelReason, DateTime? reservedAt, String? pickupToken
});




}
/// @nodoc
class _$PickupPassCopyWithImpl<$Res>
    implements $PickupPassCopyWith<$Res> {
  _$PickupPassCopyWithImpl(this._self, this._then);

  final PickupPass _self;
  final $Res Function(PickupPass) _then;

/// Create a copy of PickupPass
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? code = null,Object? restaurantName = null,Object? address = null,Object? windowStart = null,Object? windowEnd = null,Object? items = null,Object? total = null,Object? pricesIncludeVat = null,Object? latitude = freezed,Object? longitude = freezed,Object? status = null,Object? cancelReason = freezed,Object? reservedAt = freezed,Object? pickupToken = freezed,}) {
  return _then(PickupPass(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,restaurantName: null == restaurantName ? _self.restaurantName : restaurantName // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,windowStart: null == windowStart ? _self.windowStart : windowStart // ignore: cast_nullable_to_non_nullable
as DateTime,windowEnd: null == windowEnd ? _self.windowEnd : windowEnd // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PassItem>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,pricesIncludeVat: null == pricesIncludeVat ? _self.pricesIncludeVat : pricesIncludeVat // ignore: cast_nullable_to_non_nullable
as bool,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,reservedAt: freezed == reservedAt ? _self.reservedAt : reservedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pickupToken: freezed == pickupToken ? _self.pickupToken : pickupToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PickupPass].
extension PickupPassPatterns on PickupPass {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickupPass value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickupPass() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickupPass value)  $default,){
final _that = this;
switch (_that) {
case _PickupPass():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickupPass value)?  $default,){
final _that = this;
switch (_that) {
case _PickupPass() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String orderId,  String code,  String restaurantName,  String address,  DateTime windowStart,  DateTime windowEnd,  List<PassItem> items,  double total,  bool pricesIncludeVat,  double? latitude,  double? longitude,  String status,  String? cancelReason,  DateTime? reservedAt,  String? pickupToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickupPass() when $default != null:
return $default(_that.orderId,_that.code,_that.restaurantName,_that.address,_that.windowStart,_that.windowEnd,_that.items,_that.total,_that.pricesIncludeVat,_that.latitude,_that.longitude,_that.status,_that.cancelReason,_that.reservedAt,_that.pickupToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String orderId,  String code,  String restaurantName,  String address,  DateTime windowStart,  DateTime windowEnd,  List<PassItem> items,  double total,  bool pricesIncludeVat,  double? latitude,  double? longitude,  String status,  String? cancelReason,  DateTime? reservedAt,  String? pickupToken)  $default,) {final _that = this;
switch (_that) {
case _PickupPass():
return $default(_that.orderId,_that.code,_that.restaurantName,_that.address,_that.windowStart,_that.windowEnd,_that.items,_that.total,_that.pricesIncludeVat,_that.latitude,_that.longitude,_that.status,_that.cancelReason,_that.reservedAt,_that.pickupToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String orderId,  String code,  String restaurantName,  String address,  DateTime windowStart,  DateTime windowEnd,  List<PassItem> items,  double total,  bool pricesIncludeVat,  double? latitude,  double? longitude,  String status,  String? cancelReason,  DateTime? reservedAt,  String? pickupToken)?  $default,) {final _that = this;
switch (_that) {
case _PickupPass() when $default != null:
return $default(_that.orderId,_that.code,_that.restaurantName,_that.address,_that.windowStart,_that.windowEnd,_that.items,_that.total,_that.pricesIncludeVat,_that.latitude,_that.longitude,_that.status,_that.cancelReason,_that.reservedAt,_that.pickupToken);case _:
  return null;

}
}

}

/// @nodoc


class _PickupPass extends PickupPass {
  const _PickupPass({required this.orderId, required this.code, required this.restaurantName, required this.address, required this.windowStart, required this.windowEnd, required  List<PassItem> items, required this.total, required this.pricesIncludeVat, this.latitude, this.longitude, this.status = 'reserved', this.cancelReason, this.reservedAt, this.pickupToken}): _items = items,super._();
  

@override final  String orderId;
@override final  String code;
@override final  String restaurantName;
@override final  String address;
@override final  DateTime windowStart;
@override final  DateTime windowEnd;
 final  List<PassItem> _items;
@override List<PassItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  double total;
@override final  bool pricesIncludeVat;
@override final  double? latitude;
@override final  double? longitude;
@override@JsonKey() final  String status;
@override final  String? cancelReason;
@override final  DateTime? reservedAt;
@override final  String? pickupToken;

/// Create a copy of PickupPass
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickupPassCopyWith<_PickupPass> get copyWith => __$PickupPassCopyWithImpl<_PickupPass>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickupPass&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.code, code) || other.code == code)&&(identical(other.restaurantName, restaurantName) || other.restaurantName == restaurantName)&&(identical(other.address, address) || other.address == address)&&(identical(other.windowStart, windowStart) || other.windowStart == windowStart)&&(identical(other.windowEnd, windowEnd) || other.windowEnd == windowEnd)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.pricesIncludeVat, pricesIncludeVat) || other.pricesIncludeVat == pricesIncludeVat)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.status, status) || other.status == status)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.reservedAt, reservedAt) || other.reservedAt == reservedAt)&&(identical(other.pickupToken, pickupToken) || other.pickupToken == pickupToken));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderId,code,restaurantName,address,windowStart,windowEnd,const DeepCollectionEquality().hash(_items),total,pricesIncludeVat,latitude,longitude,status,cancelReason,reservedAt,pickupToken);
}



}

/// @nodoc
abstract mixin class _$PickupPassCopyWith<$Res> implements $PickupPassCopyWith<$Res> {
  factory _$PickupPassCopyWith(_PickupPass value, $Res Function(_PickupPass) _then) = __$PickupPassCopyWithImpl;
@override @useResult
$Res call({
 String orderId, String code, String restaurantName, String address, DateTime windowStart, DateTime windowEnd, List<PassItem> items, double total, bool pricesIncludeVat, double? latitude, double? longitude, String status, String? cancelReason, DateTime? reservedAt, String? pickupToken
});




}
/// @nodoc
class __$PickupPassCopyWithImpl<$Res>
    implements _$PickupPassCopyWith<$Res> {
  __$PickupPassCopyWithImpl(this._self, this._then);

  final _PickupPass _self;
  final $Res Function(_PickupPass) _then;

/// Create a copy of PickupPass
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? code = null,Object? restaurantName = null,Object? address = null,Object? windowStart = null,Object? windowEnd = null,Object? items = null,Object? total = null,Object? pricesIncludeVat = null,Object? latitude = freezed,Object? longitude = freezed,Object? status = null,Object? cancelReason = freezed,Object? reservedAt = freezed,Object? pickupToken = freezed,}) {
  return _then(_PickupPass(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,restaurantName: null == restaurantName ? _self.restaurantName : restaurantName // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,windowStart: null == windowStart ? _self.windowStart : windowStart // ignore: cast_nullable_to_non_nullable
as DateTime,windowEnd: null == windowEnd ? _self.windowEnd : windowEnd // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PassItem>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,pricesIncludeVat: null == pricesIncludeVat ? _self.pricesIncludeVat : pricesIncludeVat // ignore: cast_nullable_to_non_nullable
as bool,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,reservedAt: freezed == reservedAt ? _self.reservedAt : reservedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pickupToken: freezed == pickupToken ? _self.pickupToken : pickupToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
