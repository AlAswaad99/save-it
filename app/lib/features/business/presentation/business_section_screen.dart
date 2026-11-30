import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/theme/app_spacing.dart';
import 'package:save_it/core/theme/app_typography.dart';
import 'package:save_it/core/widgets/save_it_loading_state.dart';
import 'package:save_it/features/business/data/business_home.dart';
import 'package:save_it/features/business/presentation/business_chrome.dart';

/// A business tab that is part of the shell before its own screen is built.
class BusinessSectionScreen extends ConsumerWidget {
  const BusinessSectionScreen({
    required this.screenKey,
    required this.title,
    required this.message,
    super.key,
  });

  final Key screenKey;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(businessHomeProvider);
    final name = home.asData?.value.restaurantName ?? '';
    return KeyedSubtree(
      key: screenKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BusinessHeader(restaurantName: name),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(title, style: AppType.display),
          ),
          if (home.isLoading)
            const SaveItLoadingState()
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(message, style: AppType.body),
            ),
        ],
      ),
    );
  }
}

/// A screen pushed over the business shell. Later tasks replace the body.
class BusinessPushedScreen extends StatelessWidget {
  const BusinessPushedScreen({
    required this.screenKey,
    required this.title,
    super.key,
  });

  final Key screenKey;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: screenKey,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(title),
      ),
    );
  }
}
