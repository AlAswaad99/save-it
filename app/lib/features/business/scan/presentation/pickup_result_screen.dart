import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/utils/dubai_time.dart';
import 'package:save_it/core/utils/money.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/features/business/scan/application/pickup_attempt.dart';
import 'package:save_it/features/business/scan/domain/pickup_confirmation.dart';
import 'package:save_it/features/business/scan/domain/pickup_entry.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/l10n/app_localizations.dart';
import 'package:save_it/l10n/context_l10n.dart';

class PickupResultScreen extends ConsumerWidget {
  const PickupResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final attempt = ref.watch(pickupAttemptProvider);
    return Scaffold(
      key: const Key('pickup-result'),
      body: Column(
        children: [
          BusinessHeader(
            restaurantName: l10n.pickupResultTitle,
            onBack: () => _leave(context, ref, toScanner: false),
          ),
          Expanded(
            child: attempt == null
                ? Center(child: Text(l10n.errorUnknown('')))
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      if (attempt.collected != null)
                        _Collected(collected: attempt.collected!)
                      else
                        _Failure(attempt: attempt),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: attempt?.collected == null
                ? SaveItButton(
                    label: l10n.actionBackToScanner,
                    onPressed: () => _leave(context, ref, toScanner: true),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: SaveItButton(
                          label: l10n.actionDone,
                          variant: SaveItButtonVariant.secondary,
                          onPressed: () =>
                              _leave(context, ref, toScanner: false),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: SaveItButton(
                          key: const Key('scan-next'),
                          label: l10n.actionScanNext,
                          onPressed: () =>
                              _leave(context, ref, toScanner: true),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _leave(BuildContext context, WidgetRef ref, {required bool toScanner}) {
    ref.read(scanGateProvider.notifier).resume();
    if (toScanner) {
      context.go('/business/scan');
      return;
    }
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/business/scan');
  }
}

class _Collected extends StatelessWidget {
  const _Collected({required this.collected});

  final PickupCollected collected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        const _ResultMark(
          icon: Icons.check,
          color: AppColors.success,
          background: AppColors.onSuccess,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.resultCollected,
          style: AppType.title.copyWith(color: AppColors.success),
        ),
        Text(
          l10n.resultMeta(
            collected.customerName,
            l10n.itemCountLabel(collected.itemCount),
          ),
          style: AppType.body.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        SaveItCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.collectAtCounter.toUpperCase(),
                style: AppType.caption.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(formatAedCompact(collected.total), style: AppType.display),
              Text(
                l10n.inclVat,
                style: AppType.caption.copyWith(color: AppColors.textSecondary),
              ),
              const Divider(height: AppSpacing.lg),
              for (final item in collected.items) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.itemTimes(item.name, item.quantity)),
                    ),
                    Text(formatAedCompact(item.lineTotal)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.attempt});

  final PickupAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = attempt.failure;
    final code = failure?.code ?? 'UNKNOWN';
    final detail = _detail(failure?.detail);
    final copy = _copy(l10n, code, detail, attempt);
    return Column(
      children: [
        _ResultMark(
          icon: copy.icon,
          color: copy.color,
          background: copy.background,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          copy.title,
          style: AppType.title.copyWith(color: copy.color),
          textAlign: TextAlign.center,
        ),
        if (copy.body != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            copy.body!,
            style: AppType.body.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _ResultCopy {
  const _ResultCopy({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    this.body,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String? body;
}

_ResultCopy _copy(
  AppLocalizations l10n,
  String code,
  Map<String, dynamic>? detail,
  PickupAttempt attempt,
) {
  switch (code) {
    case 'SI030':
      final typed = manualPickupCode(attempt.submitted);
      return _ResultCopy(
        icon: Icons.close,
        color: AppColors.error,
        background: AppColors.errorContainer,
        title: l10n.resultInvalidTitle,
        body: typed == null
            ? l10n.resultInvalidQr(attempt.restaurantName)
            : l10n.resultInvalidBody(attempt.restaurantName, typed),
      );
    case 'SI031':
      final at = _time(detail, 'collected_at');
      return _ResultCopy(
        icon: Icons.history,
        color: AppColors.warning,
        background: AppColors.onWarning,
        title: l10n.resultDuplicateTitle,
        body: at == null ? l10n.errorSi031 : l10n.resultCollectedAt(at),
      );
    case 'SI032':
      return _ResultCopy(
        icon: Icons.timer_off,
        color: AppColors.neutral,
        background: AppColors.onNeutral,
        title: l10n.resultExpiredTitle,
        body: l10n.errorSi032,
      );
    case 'SI033':
      return _ResultCopy(
        icon: Icons.cancel_outlined,
        color: AppColors.error,
        background: AppColors.errorContainer,
        title: l10n.resultCancelledTitle,
        body: l10n.resultCancelledBody(_reason(l10n, detail?['reason'])),
      );
    case 'SI034':
      final at = _time(detail, 'starts_at');
      return _ResultCopy(
        icon: Icons.schedule,
        color: AppColors.warning,
        background: AppColors.onWarning,
        title: at == null ? l10n.errorSi034 : l10n.resultTooEarlyTitle(at),
      );
    case 'SI035':
      return _ResultCopy(
        icon: Icons.lock_outline,
        color: AppColors.warning,
        background: AppColors.onWarning,
        title: messageForCode(l10n, code, detail: attempt.failure?.detail),
      );
    default:
      return _ResultCopy(
        icon: Icons.error_outline,
        color: AppColors.error,
        background: AppColors.errorContainer,
        title: messageForCode(l10n, code, detail: attempt.failure?.detail),
      );
  }
}

class _ResultMark extends StatelessWidget {
  const _ResultMark({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: SizedBox(
          width: 72,
          height: 72,
          child: Icon(icon, color: color, size: 36),
        ),
      ),
    );
  }
}

Map<String, dynamic>? _detail(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
  } on FormatException {
    return null;
  }
  return null;
}

String? _time(Map<String, dynamic>? detail, String key) {
  final value = detail?[key];
  if (value is! String || value.isEmpty) {
    return null;
  }
  return formatDubaiTime(DateTime.parse(value));
}

String _reason(AppLocalizations l10n, Object? reason) {
  return switch (reason) {
    'sold_out' => l10n.reasonSoldOut,
    'closing_early' => l10n.reasonClosingEarly,
    'customer_request' => l10n.reasonCustomerRequest,
    'other' => l10n.reasonOther,
    final String text when text.isNotEmpty => text,
    _ => l10n.errorSi033,
  };
}
