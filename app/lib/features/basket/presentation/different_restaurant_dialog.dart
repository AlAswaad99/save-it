import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/l10n/context_l10n.dart';

class DifferentRestaurantDialog extends StatelessWidget {
  const DifferentRestaurantDialog({
    required this.currentRestaurant,
    required this.itemName,
    required this.nextRestaurant,
    super.key,
  });

  final String currentRestaurant;
  final String itemName;
  final String nextRestaurant;

  static Future<bool> show(
    BuildContext context, {
    required String currentRestaurant,
    required String itemName,
    required String nextRestaurant,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => DifferentRestaurantDialog(
        currentRestaurant: currentRestaurant,
        itemName: itemName,
        nextRestaurant: nextRestaurant,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.newBasketTitle, style: AppType.headline),
      content: Text(
        l10n.newBasketBody(currentRestaurant, itemName, nextRestaurant),
      ),
      actions: [
        SaveItButton(
          label: l10n.actionClearAndAdd,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        SaveItButton(
          label: l10n.actionCancel,
          variant: SaveItButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
