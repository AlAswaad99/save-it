import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:save_it/features/orders/application/reserve_controller.dart';
import 'package:save_it/features/orders/data/reserve_gateway.dart';
import 'package:save_it/features/orders/domain/reservation.dart';

void main() {
  const line = BasketLine(
    listingId: 'croissant',
    qty: 2,
    name: 'Croissant box',
    price: '15.00',
  );

  test('a successful reserve returns the order', () async {
    final gateway = _FakeGateway(
      reservation: Reservation(
        orderId: 'order-1',
        code: 'K7Q2MX',
        total: 30,
        windowStart: DateTime.utc(2026, 11, 23, 16),
        windowEnd: DateTime.utc(2026, 11, 23, 17, 30),
      ),
    );
    final result = await ReserveController(gateway)
        .submit(restaurantId: 'olive', lines: const [line]);
    expect(result, isA<ReserveSuccess>());
    final success = result as ReserveSuccess;
    expect(success.reservation.code, 'K7Q2MX');
    expect(success.reservation.orderId, 'order-1');
    expect(gateway.calls, 1);
    expect(gateway.lastItems.single['quantity'], 2);
  });

  test('SI002 carries the support email', () {
    final outcome = outcomeFromException(
      const AppException(
        'SI002',
        detail: '{"support_email":"contact@arisehub.org"}',
      ),
    );
    expect(outcome, isA<ReserveRejected>());
    final rejected = outcome as ReserveRejected;
    expect(rejected.code, 'SI002');
    expect(rejected.supportEmail, 'contact@arisehub.org');
  });

  test('SI005 names the listing and the stock left', () {
    final outcome = outcomeFromException(
      const AppException(
        'SI005',
        detail: '{"listing_id":"croissant","available":1}',
      ),
    );
    expect(outcome, isA<ReserveStockChanged>());
    final changed = outcome as ReserveStockChanged;
    expect(changed.issue.listingId, 'croissant');
    expect(changed.issue.available, 1);
  });

  test('SI006 with no stock figure means nothing is left', () {
    final outcome = outcomeFromException(
      const AppException('SI006', detail: '{"listing_id":"croissant"}'),
    );
    final changed = outcome as ReserveStockChanged;
    expect(changed.issue.available, 0);
  });
}

class _FakeGateway implements ReserveGateway {
  _FakeGateway({required this.reservation});

  final Reservation reservation;
  var calls = 0;
  List<Map<String, Object>> lastItems = const [];

  @override
  Future<Reservation> reserve({
    required String restaurantId,
    required List<BasketLine> lines,
  }) async {
    calls += 1;
    lastItems = [
      for (final line in lines)
        {'listing_id': line.listingId, 'quantity': line.qty},
    ];
    return reservation;
  }
}
