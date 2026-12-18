// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'customer_order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CustomerOrder {

 String get id; String get code; String get status; String get restaurantName; String get address; DateTime get windowStart; DateTime get windowEnd; double get total; List<PassItem> get items; double? get latitude; double? get longitude; String? get cancelReason; String? get cancelNote; DateTime? get reservedAt; DateTime Function()? get serverTime;
/// Create a copy of CustomerOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerOrderCopyWith<CustomerOrder> get copyWith => _$CustomerOrderCopyWithImpl<CustomerOrder>(this as CustomerOrder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CustomerOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerOrder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.restaurantName, _this.restaurantName) || other.restaurantName == _this.restaurantName)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.windowStart, _this.windowStart) || other.windowStart == _this.windowStart)&&(identical(other.windowEnd, _this.windowEnd) || other.windowEnd == _this.windowEnd)&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.cancelNote, _this.cancelNote) || other.cancelNote == _this.cancelNote)&&(identical(other.reservedAt, _this.reservedAt) || other.reservedAt == _this.reservedAt)&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime));
}


@override
int get hashCode {
  final _this = this as CustomerOrder;
  return Object.hash(runtimeType,_this.id,_this.code,_this.status,_this.restaurantName,_this.address,_this.windowStart,_this.windowEnd,_this.total,const DeepCollectionEquality().hash(_this.items),_this.latitude,_this.longitude,_this.cancelReason,_this.cancelNote,_this.reservedAt,_this.serverTime);
}



}

/// @nodoc
abstract mixin class $CustomerOrderCopyWith<$Res>  {
  factory $CustomerOrderCopyWith(CustomerOrder value, $Res Function(CustomerOrder) _then) = _$CustomerOrderCopyWithImpl;
@useResult
$Res call({
 String id, String code, String status, String restaurantName, String address, DateTime windowStart, DateTime windowEnd, double total, List<PassItem> items, double? latitude, double? longitude, String? cancelReason, String? cancelNote, DateTime? reservedAt, DateTime Function()? serverTime
});




}
/// @nodoc
class _$CustomerOrderCopyWithImpl<$Res>
    implements $CustomerOrderCopyWith<$Res> {
  _$CustomerOrderCopyWithImpl(this._self, this._then);

  final CustomerOrder _self;
  final $Res Function(CustomerOrder) _then;

/// Create a copy of CustomerOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? status = null,Object? restaurantName = null,Object? address = null,Object? windowStart = null,Object? windowEnd = null,Object? total = null,Object? items = null,Object? latitude = freezed,Object? longitude = freezed,Object? cancelReason = freezed,Object? cancelNote = freezed,Object? reservedAt = freezed,Object? serverTime = freezed,}) {
  return _then(CustomerOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,restaurantName: null == restaurantName ? _self.restaurantName : restaurantName // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,windowStart: null == windowStart ? _self.windowStart : windowStart // ignore: cast_nullable_to_non_nullable
as DateTime,windowEnd: null == windowEnd ? _self.windowEnd : windowEnd // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PassItem>,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,cancelNote: freezed == cancelNote ? _self.cancelNote : cancelNote // ignore: cast_nullable_to_non_nullable
as String?,reservedAt: freezed == reservedAt ? _self.reservedAt : reservedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,serverTime: freezed == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime Function()?,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerOrder].
extension CustomerOrderPatterns on CustomerOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerOrder value)  $default,){
final _that = this;
switch (_that) {
case _CustomerOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerOrder value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String status,  String restaurantName,  String address,  DateTime windowStart,  DateTime windowEnd,  double total,  List<PassItem> items,  double? latitude,  double? longitude,  String? cancelReason,  String? cancelNote,  DateTime? reservedAt,  DateTime Function()? serverTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerOrder() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.restaurantName,_that.address,_that.windowStart,_that.windowEnd,_that.total,_that.items,_that.latitude,_that.longitude,_that.cancelReason,_that.cancelNote,_that.reservedAt,_that.serverTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String status,  String restaurantName,  String address,  DateTime windowStart,  DateTime windowEnd,  double total,  List<PassItem> items,  double? latitude,  double? longitude,  String? cancelReason,  String? cancelNote,  DateTime? reservedAt,  DateTime Function()? serverTime)  $default,) {final _that = this;
switch (_that) {
case _CustomerOrder():
return $default(_that.id,_that.code,_that.status,_that.restaurantName,_that.address,_that.windowStart,_that.windowEnd,_that.total,_that.items,_that.latitude,_that.longitude,_that.cancelReason,_that.cancelNote,_that.reservedAt,_that.serverTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String status,  String restaurantName,  String address,  DateTime windowStart,  DateTime windowEnd,  double total,  List<PassItem> items,  double? latitude,  double? longitude,  String? cancelReason,  String? cancelNote,  DateTime? reservedAt,  DateTime Function()? serverTime)?  $default,) {final _that = this;
switch (_that) {
case _CustomerOrder() when $default != null:
return $default(_that.id,_that.code,_that.status,_that.restaurantName,_that.address,_that.windowStart,_that.windowEnd,_that.total,_that.items,_that.latitude,_that.longitude,_that.cancelReason,_that.cancelNote,_that.reservedAt,_that.serverTime);case _:
  return null;

}
}

}

/// @nodoc


class _CustomerOrder extends CustomerOrder {
  const _CustomerOrder({required this.id, required this.code, required this.status, required this.restaurantName, required this.address, required this.windowStart, required this.windowEnd, required this.total, required  List<PassItem> items, this.latitude, this.longitude, this.cancelReason, this.cancelNote, this.reservedAt, this.serverTime}): _items = items,super._();
  

@override final  String id;
@override final  String code;
@override final  String status;
@override final  String restaurantName;
@override final  String address;
@override final  DateTime windowStart;
@override final  DateTime windowEnd;
@override final  double total;
 final  List<PassItem> _items;
@override List<PassItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  double? latitude;
@override final  double? longitude;
@override final  String? cancelReason;
@override final  String? cancelNote;
@override final  DateTime? reservedAt;
@override final  DateTime Function()? serverTime;

/// Create a copy of CustomerOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerOrderCopyWith<_CustomerOrder> get copyWith => __$CustomerOrderCopyWithImpl<_CustomerOrder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.status, status) || other.status == status)&&(identical(other.restaurantName, restaurantName) || other.restaurantName == restaurantName)&&(identical(other.address, address) || other.address == address)&&(identical(other.windowStart, windowStart) || other.windowStart == windowStart)&&(identical(other.windowEnd, windowEnd) || other.windowEnd == windowEnd)&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.cancelNote, cancelNote) || other.cancelNote == cancelNote)&&(identical(other.reservedAt, reservedAt) || other.reservedAt == reservedAt)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,code,status,restaurantName,address,windowStart,windowEnd,total,const DeepCollectionEquality().hash(_items),latitude,longitude,cancelReason,cancelNote,reservedAt,serverTime);
}



}

/// @nodoc
abstract mixin class _$CustomerOrderCopyWith<$Res> implements $CustomerOrderCopyWith<$Res> {
  factory _$CustomerOrderCopyWith(_CustomerOrder value, $Res Function(_CustomerOrder) _then) = __$CustomerOrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String status, String restaurantName, String address, DateTime windowStart, DateTime windowEnd, double total, List<PassItem> items, double? latitude, double? longitude, String? cancelReason, String? cancelNote, DateTime? reservedAt, DateTime Function()? serverTime
});




}
/// @nodoc
class __$CustomerOrderCopyWithImpl<$Res>
    implements _$CustomerOrderCopyWith<$Res> {
  __$CustomerOrderCopyWithImpl(this._self, this._then);

  final _CustomerOrder _self;
  final $Res Function(_CustomerOrder) _then;

/// Create a copy of CustomerOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? status = null,Object? restaurantName = null,Object? address = null,Object? windowStart = null,Object? windowEnd = null,Object? total = null,Object? items = null,Object? latitude = freezed,Object? longitude = freezed,Object? cancelReason = freezed,Object? cancelNote = freezed,Object? reservedAt = freezed,Object? serverTime = freezed,}) {
  return _then(_CustomerOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,restaurantName: null == restaurantName ? _self.restaurantName : restaurantName // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,windowStart: null == windowStart ? _self.windowStart : windowStart // ignore: cast_nullable_to_non_nullable
as DateTime,windowEnd: null == windowEnd ? _self.windowEnd : windowEnd // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PassItem>,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,cancelNote: freezed == cancelNote ? _self.cancelNote : cancelNote // ignore: cast_nullable_to_non_nullable
as String?,reservedAt: freezed == reservedAt ? _self.reservedAt : reservedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,serverTime: freezed == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime Function()?,
  ));
}


}

/// @nodoc
mixin _$CustomerOrders {

 List<CustomerOrder> get active; List<CustomerOrder> get past; bool get hasMore; bool get loadingMore; bool get pageFailed;
/// Create a copy of CustomerOrders
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerOrdersCopyWith<CustomerOrders> get copyWith => _$CustomerOrdersCopyWithImpl<CustomerOrders>(this as CustomerOrders, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CustomerOrders;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerOrders&&const DeepCollectionEquality().equals(other.active, _this.active)&&const DeepCollectionEquality().equals(other.past, _this.past)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.pageFailed, _this.pageFailed) || other.pageFailed == _this.pageFailed));
}


@override
int get hashCode {
  final _this = this as CustomerOrders;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.active),const DeepCollectionEquality().hash(_this.past),_this.hasMore,_this.loadingMore,_this.pageFailed);
}

@override
String toString() {
  final _this = this as CustomerOrders;
  return 'CustomerOrders(active: ${_this.active}, past: ${_this.past}, hasMore: ${_this.hasMore}, loadingMore: ${_this.loadingMore}, pageFailed: ${_this.pageFailed})';
}


}

/// @nodoc
abstract mixin class $CustomerOrdersCopyWith<$Res>  {
  factory $CustomerOrdersCopyWith(CustomerOrders value, $Res Function(CustomerOrders) _then) = _$CustomerOrdersCopyWithImpl;
@useResult
$Res call({
 List<CustomerOrder> active, List<CustomerOrder> past, bool hasMore, bool loadingMore, bool pageFailed
});




}
/// @nodoc
class _$CustomerOrdersCopyWithImpl<$Res>
    implements $CustomerOrdersCopyWith<$Res> {
  _$CustomerOrdersCopyWithImpl(this._self, this._then);

  final CustomerOrders _self;
  final $Res Function(CustomerOrders) _then;

/// Create a copy of CustomerOrders
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? active = null,Object? past = null,Object? hasMore = null,Object? loadingMore = null,Object? pageFailed = null,}) {
  return _then(CustomerOrders(
active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as List<CustomerOrder>,past: null == past ? _self.past : past // ignore: cast_nullable_to_non_nullable
as List<CustomerOrder>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,pageFailed: null == pageFailed ? _self.pageFailed : pageFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerOrders].
extension CustomerOrdersPatterns on CustomerOrders {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerOrders value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerOrders() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerOrders value)  $default,){
final _that = this;
switch (_that) {
case _CustomerOrders():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerOrders value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerOrders() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CustomerOrder> active,  List<CustomerOrder> past,  bool hasMore,  bool loadingMore,  bool pageFailed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerOrders() when $default != null:
return $default(_that.active,_that.past,_that.hasMore,_that.loadingMore,_that.pageFailed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CustomerOrder> active,  List<CustomerOrder> past,  bool hasMore,  bool loadingMore,  bool pageFailed)  $default,) {final _that = this;
switch (_that) {
case _CustomerOrders():
return $default(_that.active,_that.past,_that.hasMore,_that.loadingMore,_that.pageFailed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CustomerOrder> active,  List<CustomerOrder> past,  bool hasMore,  bool loadingMore,  bool pageFailed)?  $default,) {final _that = this;
switch (_that) {
case _CustomerOrders() when $default != null:
return $default(_that.active,_that.past,_that.hasMore,_that.loadingMore,_that.pageFailed);case _:
  return null;

}
}

}

/// @nodoc


class _CustomerOrders extends CustomerOrders {
  const _CustomerOrders({ List<CustomerOrder> active = const [],  List<CustomerOrder> past = const [], this.hasMore = false, this.loadingMore = false, this.pageFailed = false}): _active = active,_past = past,super._();
  

 final  List<CustomerOrder> _active;
@override@JsonKey() List<CustomerOrder> get active {
  if (_active is EqualUnmodifiableListView) return _active;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_active);
}

 final  List<CustomerOrder> _past;
@override@JsonKey() List<CustomerOrder> get past {
  if (_past is EqualUnmodifiableListView) return _past;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_past);
}

@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool loadingMore;
@override@JsonKey() final  bool pageFailed;

/// Create a copy of CustomerOrders
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerOrdersCopyWith<_CustomerOrders> get copyWith => __$CustomerOrdersCopyWithImpl<_CustomerOrders>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerOrders&&const DeepCollectionEquality().equals(other.active, _active)&&const DeepCollectionEquality().equals(other.past, _past)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.pageFailed, pageFailed) || other.pageFailed == pageFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_active),const DeepCollectionEquality().hash(_past),hasMore,loadingMore,pageFailed);
}

@override
String toString() {
    return 'CustomerOrders(active: $active, past: $past, hasMore: $hasMore, loadingMore: $loadingMore, pageFailed: $pageFailed)';
}


}

/// @nodoc
abstract mixin class _$CustomerOrdersCopyWith<$Res> implements $CustomerOrdersCopyWith<$Res> {
  factory _$CustomerOrdersCopyWith(_CustomerOrders value, $Res Function(_CustomerOrders) _then) = __$CustomerOrdersCopyWithImpl;
@override @useResult
$Res call({
 List<CustomerOrder> active, List<CustomerOrder> past, bool hasMore, bool loadingMore, bool pageFailed
});




}
/// @nodoc
class __$CustomerOrdersCopyWithImpl<$Res>
    implements _$CustomerOrdersCopyWith<$Res> {
  __$CustomerOrdersCopyWithImpl(this._self, this._then);

  final _CustomerOrders _self;
  final $Res Function(_CustomerOrders) _then;

/// Create a copy of CustomerOrders
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? active = null,Object? past = null,Object? hasMore = null,Object? loadingMore = null,Object? pageFailed = null,}) {
  return _then(_CustomerOrders(
active: null == active ? _self._active : active // ignore: cast_nullable_to_non_nullable
as List<CustomerOrder>,past: null == past ? _self._past : past // ignore: cast_nullable_to_non_nullable
as List<CustomerOrder>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,pageFailed: null == pageFailed ? _self.pageFailed : pageFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
