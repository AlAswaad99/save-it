import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/features/notifications/domain/push_route.dart';

void main() {
  const order = 'f1100000-0000-0000-0000-0000000000e1';

  test('a customer order route is kept', () {
    expect(pushRoute('/orders/$order'), '/orders/$order');
  });

  test('a restaurant order route is kept', () {
    expect(pushRoute('/business/orders/$order'), '/business/orders/$order');
  });

  test('the route is read from the push data', () {
    expect(
      pushRouteFromData({'route': '/orders/$order', 'order_id': order}),
      '/orders/$order',
    );
  });

  test('other routes are ignored', () {
    expect(pushRoute('/explore'), isNull);
    expect(pushRoute('/orders'), isNull);
    expect(pushRoute('/orders/$order/extra'), isNull);
    expect(pushRoute('/business/orders/not-a-uuid'), isNull);
    expect(pushRoute('https://example.com/orders/$order'), isNull);
    expect(pushRoute(null), isNull);
    expect(pushRouteFromData({}), isNull);
  });
}
