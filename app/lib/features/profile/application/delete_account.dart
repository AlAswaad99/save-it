import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/session/app_session_controller.dart';
import 'package:save_it/features/profile/data/delete_account.dart';

final deleteAccountProvider = Provider<Future<String?> Function()>((ref) {
  final gateway = ref.watch(deleteAccountGatewayProvider);
  return () async {
    final blocked = await gateway.deleteAccount();
    if (blocked == null && ref.mounted) {
      await ref.read(appSessionProvider.notifier).signOut();
    }
    return blocked;
  };
});
