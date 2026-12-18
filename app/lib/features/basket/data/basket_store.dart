import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/basket/domain/basket.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class BasketStore {
  Future<Basket> read();

  Future<void> write(Basket basket);
}

class PreferencesBasketStore implements BasketStore {
  static const key = 'basket';

  @override
  Future<Basket> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) {
      return const Basket.empty();
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return const Basket.empty();
    }
    return Basket.fromJson(decoded.cast<String, Object?>());
  }

  @override
  Future<void> write(Basket basket) async {
    final prefs = await SharedPreferences.getInstance();
    if (basket.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await prefs.setString(key, jsonEncode(basket.toJson()));
  }
}

class MemoryBasketStore implements BasketStore {
  Basket basket = const Basket.empty();

  @override
  Future<Basket> read() async => basket;

  @override
  Future<void> write(Basket basket) async {
    this.basket = basket;
  }
}

final basketStoreProvider = Provider<BasketStore>(
  (ref) => PreferencesBasketStore(),
);

class BasketController extends AsyncNotifier<Basket> {
  @override
  Future<Basket> build() => ref.watch(basketStoreProvider).read();

  Future<void> completeCheckout(Basket submitted) async {
    if (state.value != submitted) return;
    state = const AsyncData(Basket.empty());
    try {
      await ref.read(basketStoreProvider).write(const Basket.empty());
    } catch (_) {
      // Keep the confirmed basket cleared in memory even if disk is full.
    }
  }

  Future<void> save(Basket basket) async {
    await ref.read(basketStoreProvider).write(basket);
    state = AsyncData(basket);
  }

  /// True when the line is in the basket. False when another restaurant is already there.
  Future<bool> tryAdd({
    required String restaurantId,
    required String restaurantName,
    required BasketLine line,
  }) async {
    final current = state.value ?? await future;
    if (!current.isEmpty && current.restaurantId != restaurantId) {
      return false;
    }
    await save(_withLine(current, restaurantId, restaurantName, line));
    return true;
  }

  Future<void> setQuantity({
    required String listingId,
    required int quantity,
    required int cap,
  }) async {
    final current = state.value ?? await future;
    final qty = math.min(math.max(quantity, 0), cap);
    final lines = [
      for (final line in current.lines)
        if (line.listingId == listingId)
          if (qty > 0)
            BasketLine(
              listingId: line.listingId,
              qty: qty,
              name: line.name,
              price: line.price,
            )
          else
            null
        else
          line,
    ].whereType<BasketLine>().toList();
    await save(
      lines.isEmpty
          ? const Basket.empty()
          : Basket(
              restaurantId: current.restaurantId,
              restaurantName: current.restaurantName,
              lines: lines,
            ),
    );
  }

  Future<void> remove(String listingId) {
    return setQuantity(listingId: listingId, quantity: 0, cap: 0);
  }

  Future<void> replaceWith({
    required String restaurantId,
    required String restaurantName,
    required BasketLine line,
  }) {
    return save(
      Basket(
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        lines: [line],
      ),
    );
  }

  /// Drops lines that are gone and lowers a quantity that is over the cap.
  Future<void> reconcile({
    required String restaurantId,
    required int maxUnits,
    required Map<String, int> availableByListing,
  }) async {
    final current = state.value ?? await future;
    if (current.isEmpty || current.restaurantId != restaurantId) {
      return;
    }
    final next = <BasketLine>[];
    for (final line in current.lines) {
      final available = availableByListing[line.listingId];
      if (available == null || available <= 0) {
        continue;
      }
      final cap = math.min(maxUnits, available);
      final qty = math.min(line.qty, cap);
      if (qty > 0) {
        next.add(
          BasketLine(
            listingId: line.listingId,
            qty: qty,
            name: line.name,
            price: line.price,
          ),
        );
      }
    }
    if (next.length == current.lines.length &&
        _sameQuantities(next, current.lines)) {
      return;
    }
    await save(
      next.isEmpty
          ? const Basket.empty()
          : Basket(
              restaurantId: current.restaurantId,
              restaurantName: current.restaurantName,
              lines: next,
            ),
    );
  }
}

Basket _withLine(
  Basket current,
  String restaurantId,
  String restaurantName,
  BasketLine line,
) {
  final lines = [
    for (final existing in current.lines)
      if (existing.listingId != line.listingId) existing,
    if (line.qty > 0) line,
  ];
  if (lines.isEmpty) {
    return const Basket.empty();
  }
  return Basket(
    restaurantId: restaurantId,
    restaurantName: restaurantName,
    lines: lines,
  );
}

bool _sameQuantities(List<BasketLine> next, List<BasketLine> current) {
  if (next.length != current.length) {
    return false;
  }
  for (var i = 0; i < next.length; i++) {
    if (next[i].listingId != current[i].listingId ||
        next[i].qty != current[i].qty) {
      return false;
    }
  }
  return true;
}

final basketProvider = AsyncNotifierProvider<BasketController, Basket>(
  BasketController.new,
);
