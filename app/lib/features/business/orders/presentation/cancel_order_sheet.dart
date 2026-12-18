import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/app_exception.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/features/business/orders/application/restaurant_orders_provider.dart';
import 'package:save_it/features/business/orders/data/cancel_order.dart';
import 'package:save_it/features/business/orders/domain/restaurant_order.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/l10n/app_localizations.dart';
import 'package:save_it/l10n/context_l10n.dart';

/// B-11. A reason is required. Other also needs the note the database stores.
class CancelOrderSheet extends ConsumerStatefulWidget {
  const CancelOrderSheet({required this.order, super.key});

  final RestaurantOrder order;

  static Future<void> show(BuildContext context, RestaurantOrder order) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => CancelOrderSheet(order: order),
    );
  }

  @override
  ConsumerState<CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends ConsumerState<CancelOrderSheet> {
  static const _reasons = ['sold_out', 'closing_early', 'other'];

  final _note = TextEditingController();
  String? _reason;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _ready {
    if (_busy || _reason == null) {
      return false;
    }
    if (_reason == 'other' && _note.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  Future<void> _confirm() async {
    if (!_ready) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(cancelOrderGatewayProvider)
          .cancel(
            orderId: widget.order.id,
            reason: _reason!,
            note: _reason == 'other' ? _note.text.trim() : null,
          );
      ref.invalidate(restaurantOrdersProvider);
      ref.invalidate(businessHomeProvider);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _error = messageForCode(
            context.l10n,
            error.code,
            detail: error.detail,
          );
          _busy = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = context.l10n.errorUnknown('$error');
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.cancelOrderTitle(widget.order.customerName),
            style: AppType.title,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.reasonRequired, style: AppType.caption),
          RadioGroup<String>(
            groupValue: _reason,
            onChanged: (value) {
              if (_busy) {
                return;
              }
              setState(() => _reason = value);
            },
            child: Column(
              children: [
                for (final reason in _reasons)
                  RadioListTile<String>(
                    key: Key('cancel-reason-$reason'),
                    value: reason,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_label(l10n, reason)),
                  ),
              ],
            ),
          ),
          if (_reason == 'other')
            TextField(
              key: const Key('cancel-note'),
              controller: _note,
              enabled: !_busy,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.cancelOtherHint),
              onChanged: (_) => setState(() {}),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.cancelNotifyNote(widget.order.customerName),
            style: AppType.body.copyWith(color: AppColors.textSecondary),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              key: const Key('cancel-order-error'),
              style: AppType.body.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SaveItButton(
            key: const Key('cancel-order-confirm'),
            label: l10n.actionCancelOrder,
            variant: SaveItButtonVariant.destructive,
            isLoading: _busy,
            onPressed: _ready ? _confirm : null,
          ),
          const SizedBox(height: AppSpacing.xs),
          SaveItButton(
            key: const Key('cancel-order-keep'),
            label: l10n.actionKeepOrder,
            variant: SaveItButtonVariant.secondary,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

String _label(AppLocalizations l10n, String reason) {
  return switch (reason) {
    'sold_out' => l10n.reasonSoldOut,
    'closing_early' => l10n.reasonClosingEarly,
    _ => l10n.reasonOther,
  };
}
