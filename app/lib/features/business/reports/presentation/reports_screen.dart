import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_button.dart';
import 'package:save_it/core/widgets/save_it_card.dart';
import 'package:save_it/core/widgets/save_it_error_state.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/reports/data/payout_reports.dart';
import 'package:save_it/features/business/reports/domain/payout_report.dart';
import 'package:save_it/features/business/shared/presentation/business_chrome.dart';
import 'package:save_it/features/business/today/application/business_home_provider.dart';
import 'package:save_it/l10n/context_l10n.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime? _selected;
  bool _sharing = false;

  Future<void> _export(BuildContext button, String month) async {
    final l10n = context.l10n;
    final format = await showModalBottomSheet<ReportFormat>(
      context: button,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.reportFormatTitle, style: AppType.headline),
              const SizedBox(height: 16),
              SaveItButton(
                label: l10n.actionDownloadPdf,
                onPressed: () => Navigator.pop(sheet, ReportFormat.pdf),
              ),
              const SizedBox(height: 10),
              SaveItButton(
                label: l10n.actionDownloadCsv,
                variant: SaveItButtonVariant.secondary,
                onPressed: () => Navigator.pop(sheet, ReportFormat.csv),
              ),
            ],
          ),
        ),
      ),
    );
    if (format == null || !mounted || !button.mounted || _sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await ref.read(downloadReportProvider)(month, format);
      if (!mounted ||
          !button.mounted ||
          ModalRoute.of(button)?.isCurrent != true ||
          !TickerMode.valuesOf(button).enabled) {
        return;
      }
      final box = button.findRenderObject()! as RenderBox;
      final origin = box.localToGlobal(Offset.zero) & box.size;
      await ref.read(shareReportProvider)(bytes, month, format, origin);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.reportShareError)));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(businessHomeProvider);
    final l10n = context.l10n;
    return Column(
      key: const Key('business-reports'),
      children: [
        BusinessHeader(restaurantName: home.value?.restaurantName ?? ''),
        Expanded(
          child: home.when(
            loading: () => const SaveItLoadingState(),
            error: (_, _) => Center(
              child: SaveItErrorState(
                title: l10n.galleryErrorTitle,
                message: l10n.reportLoadError,
                onRetry: () => ref.invalidate(businessHomeProvider),
              ),
            ),
            data: (home) => _month(home.summary.date),
          ),
        ),
      ],
    );
  }

  Widget _month(DateTime today) {
    final l10n = context.l10n;
    final current = DateTime.utc(today.year, today.month);
    final date = _selected ?? current;
    final month = DateFormat('yyyy-MM', 'en').format(date);
    final provider = payoutReportProvider(month);
    final result = ref.watch(provider);
    final rows = result.value?.rows;
    final labels = MaterialLocalizations.of(context);

    void move(int delta) {
      final next = DateTime.utc(date.year, date.month + delta);
      setState(() => _selected = next == current ? null : next);
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(businessHomeProvider);
        ref.invalidate(provider);
        try {
          await ref.read(provider.future);
        } catch (_) {
          // The inline error state provides a retry.
        }
      },
      child: ListView.builder(
        key: ValueKey(month),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 1 + (rows?.length ?? 0),
        itemBuilder: (context, index) {
          if (index > 0) {
            final row = rows![index - 1];
            return Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(
                top: index == 1 ? const Radius.circular(16) : Radius.zero,
                bottom: index == rows.length
                    ? const Radius.circular(16)
                    : Radius.zero,
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                shape: index == 1
                    ? null
                    : const Border(
                        top: BorderSide(color: AppColors.disabled, width: 0.5),
                      ),
                title: Text(
                  '${DateFormat('d MMM', 'en').format(row.day)} · ${row.code}',
                  style: AppType.body,
                ),
                trailing: Text(_aed(row.total), style: AppType.label),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.tabReports, style: AppType.display),
              const SizedBox(height: 12),
              Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: labels.previousMonthTooltip,
                      onPressed: !_sharing ? () => move(-1) : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM('en').format(date),
                        textAlign: TextAlign.center,
                        style: AppType.headline,
                      ),
                    ),
                    IconButton(
                      tooltip: labels.nextMonthTooltip,
                      onPressed: !_sharing && date.isBefore(current)
                          ? () => move(1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              result.when(
                loading: () => const SaveItLoadingState(),
                error: (_, _) => SaveItErrorState(
                  title: l10n.galleryErrorTitle,
                  message: l10n.reportLoadError,
                  onRetry: () => ref.invalidate(provider),
                ),
                data: (report) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Pair(
                      _stat(report.orders.toString(), l10n.statCollectedOrders),
                      _stat(_aed(report.sales), l10n.statSales),
                    ),
                    const SizedBox(height: 12),
                    SaveItCard(
                      child: Column(
                        children: [
                          _line(l10n.reportCommission, _aed(report.commission)),
                          const Divider(height: 26),
                          _line(
                            l10n.amountDue,
                            _aed(report.due),
                            emphasis: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Builder(
                      builder: (button) => SaveItButton(
                        label: l10n.actionDownloadReport,
                        isLoading: _sharing,
                        onPressed: _sharing
                            ? null
                            : () => _export(button, month),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.statCollectedOrders.toUpperCase(),
                      style: AppType.caption.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (report.rows.isEmpty)
                      SaveItCard(child: Text(l10n.reportEmpty)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _line(String label, String value, {bool emphasis = false}) => Row(
    children: [
      Expanded(
        child: Text(label, style: emphasis ? AppType.label : AppType.body),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: emphasis ? AppType.title : AppType.label,
        ),
      ),
    ],
  );

  Widget _stat(String value, String label) => SaveItCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppType.title),
        Text(label, style: AppType.caption),
      ],
    ),
  );
}

// Group only the whole part. Never recalculate or round the server's amounts.
String _aed(String amount) {
  final parts = amount.split('.');
  final whole = NumberFormat.decimalPattern('en')
      .format(int.parse(parts.first));
  return parts.last == '00' ? 'AED $whole' : 'AED $whole.${parts.last}';
}

class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);
  final Widget first;
  final Widget second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 310 ||
          MediaQuery.textScalerOf(context).scale(14) > 17) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 10), second],
        );
      }
      return Row(
        children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
        ],
      );
    },
  );
}
