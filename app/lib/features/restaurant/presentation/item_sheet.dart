import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/cached_storage_image.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/restaurant/domain/restaurant_page.dart';
import 'package:save_it/l10n/context_l10n.dart';

/// The most a customer can add: the settings limit and the stock left.
int stepperCap({required int limit, required int available}) {
  final cap = math.min(limit, available);
  return cap < 0 ? 0 : cap;
}

/// Whole-number percent off, truncated, for the item sheet.
int discountPercent({required double original, required double price}) {
  if (original <= 0) {
    return 0;
  }
  return ((original - price) / original * 100).floor();
}

class ItemSheet extends StatefulWidget {
  const ItemSheet({
    required this.listing,
    required this.restaurantName,
    required this.maxUnits,
    super.key,
  });

  final RestaurantListing listing;
  final String restaurantName;
  final int maxUnits;

  static Future<int?> show(
    BuildContext context, {
    required RestaurantListing listing,
    required String restaurantName,
    required int maxUnits,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => ItemSheet(
        listing: listing,
        restaurantName: restaurantName,
        maxUnits: maxUnits,
      ),
    );
  }

  @override
  State<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<ItemSheet> {
  late int _qty;

  int get _cap =>
      stepperCap(limit: widget.maxUnits, available: widget.listing.available);

  @override
  void initState() {
    super.initState();
    _qty = _cap == 0 ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final listing = widget.listing;
    final total = formatAedCompact(listing.price * _qty);
    final off = discountPercent(
      original: listing.originalPrice,
      price: listing.price,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (listing.photoUrl != null) ...[
            SizedBox(
              height: 160,
              width: double.infinity,
              child: CachedStorageImage(
                bucket: 'listing-photos',
                path: listing.photoUrl,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Row(
            children: [
              Expanded(child: Text(listing.name, style: AppType.title)),
              Text(l10n.itemsLeft(listing.available)),
            ],
          ),
          Text(
            '${listing.category} · ${widget.restaurantName}',
            style: AppType.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$total  ${formatAedCompact(listing.originalPrice)}  ${l10n.percentOff(off)}',
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.quantity, style: AppType.label),
                    Text(
                      l10n.maxPerOrder(widget.maxUnits),
                      style: AppType.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('stepper-minus'),
                onPressed: _qty <= 1 ? null : () => setState(() => _qty -= 1),
                icon: const Icon(Icons.remove),
              ),
              Text('$_qty', key: const Key('stepper-qty')),
              IconButton(
                key: const Key('stepper-plus'),
                onPressed: _qty >= _cap
                    ? null
                    : () => setState(() => _qty += 1),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SaveItButton(
            label: l10n.addToBasket(total),
            onPressed: _cap == 0 ? null : () => Navigator.of(context).pop(_qty),
          ),
        ],
      ),
    );
  }
}
