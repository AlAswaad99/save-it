import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/orders/data/notification_prompt.dart';
import 'package:save_it/l10n/context_l10n.dart';

/// Asks once, after the first reservation (C-18), then stores the token.
Future<void> offerReservationNotifications({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final prompts = ref.read(notificationPromptStoreProvider);
  if (await prompts.hasSeen()) {
    return;
  }
  if (!context.mounted) {
    return;
  }
  final allow = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const NotificationPromptDialog(),
  );
  await prompts.markSeen();
  if (allow != true) {
    return;
  }
  final push = ref.read(pushClientProvider);
  final granted = await push.requestPermission();
  if (!granted) {
    return;
  }
  final token = await push.token();
  final userId = ref.read(accountIdProvider).userId;
  if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
    return;
  }
  await ref
      .read(deviceTokenStoreProvider)
      .save(userId: userId, token: token, platform: pushPlatform());
}

class NotificationPromptDialog extends StatelessWidget {
  const NotificationPromptDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.reservationConfirmed),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.remindBeforePickup),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.reminderBody),
        ],
      ),
      actions: [
        SaveItButton(
          label: l10n.notNow,
          variant: SaveItButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SaveItButton(
          label: l10n.allowNotifications,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
