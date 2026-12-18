import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/l10n/context_l10n.dart';

Future<bool> confirmRemoveListing(
  BuildContext context, {
  required String name,
  required int reserved,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        key: const Key('remove-listing-dialog'),
        icon: const Icon(Icons.delete_outline, color: AppColors.error),
        title: Text(l10n.removeListingTitle(name)),
        content: Text(
          reserved > 0
              ? l10n.removeListingReserved(reserved)
              : l10n.removeListingPlain,
        ),
        actions: [
          SaveItButton(
            label: l10n.actionRemoveListing,
            variant: SaveItButtonVariant.destructive,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.actionCancel,
              style: AppType.label.copyWith(color: AppColors.primaryText),
            ),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
