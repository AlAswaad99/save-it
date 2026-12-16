final _orderId = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// A push may open a customer order or a restaurant order. Anything else is ignored.
String? pushRoute(Object? raw) {
  if (raw is! String) {
    return null;
  }
  final route = raw.trim();
  const business = '/business/orders/';
  const customer = '/orders/';
  if (route.startsWith(business)) {
    return _orderId.hasMatch(route.substring(business.length)) ? route : null;
  }
  if (route.startsWith(customer)) {
    return _orderId.hasMatch(route.substring(customer.length)) ? route : null;
  }
  return null;
}

String? pushRouteFromData(Map<String, dynamic> data) =>
    pushRoute(data['route']);
