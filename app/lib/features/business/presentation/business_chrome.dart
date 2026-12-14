import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:save_it/core/theme/app_colors.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/l10n/context_l10n.dart';

class BusinessHeader extends StatelessWidget {
  const BusinessHeader({required this.restaurantName, this.onBack, super.key});

  final String restaurantName;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: AppColors.textPrimary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              if (onBack != null)
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.onPrimary,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.onSuccess,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.storefront_outlined,
                              size: 14,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              l10n.businessModeBadge,
                              style: AppType.caption.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      restaurantName,
                      style: AppType.title.copyWith(color: AppColors.onPrimary),
                    ),
                  ],
                ),
              ),
              if (onBack == null)
                Semantics(
                  button: true,
                  label: l10n.businessAccount,
                  child: IconButton(
                    onPressed: () => context.push('/business/account'),
                    icon: const Icon(Icons.person_outline),
                    color: AppColors.onPrimary,
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.onPrimary),
                      minimumSize: const Size(
                        AppSpacing.minTouchTarget,
                        AppSpacing.minTouchTarget,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class BusinessShell extends StatelessWidget {
  const BusinessShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BusinessNavBar(navigationShell: navigationShell),
    );
  }
}

class BusinessNavBar extends StatelessWidget {
  const BusinessNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.home_outlined, Icons.home, l10n.tabToday),
      (
        Icons.format_list_bulleted,
        Icons.format_list_bulleted,
        l10n.tabListings,
      ),
      (Icons.qr_code_scanner, Icons.qr_code_scanner, l10n.tabScan),
      (Icons.receipt_long_outlined, Icons.receipt_long, l10n.tabOrders),
      (Icons.description_outlined, Icons.description, l10n.tabReports),
    ];
    return Material(
      color: AppColors.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavItem(
                    icon: items[index].$1,
                    selectedIcon: items[index].$2,
                    label: items[index].$3,
                    selected: navigationShell.currentIndex == index,
                    emphasized: index == 2,
                    onTap: () => navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.emphasized,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool emphasized;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryText : AppColors.textSecondary;
    final iconWidget = emphasized
        ? DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.qr_code_scanner, color: AppColors.onPrimary),
            ),
          )
        : Icon(selected ? selectedIcon : icon, color: color);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(height: AppSpacing.xxs),
            Text(
              label,
              style: AppType.caption.copyWith(
                color: emphasized ? AppColors.textSecondary : color,
                fontWeight: selected && !emphasized
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
