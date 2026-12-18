import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/profile/data/account_directory.dart';
import 'package:save_it/features/profile/domain/account_profile.dart';

class AccountProfileController extends AsyncNotifier<AccountProfile> {
  @override
  Future<AccountProfile> build() => ref.watch(accountDirectoryProvider).load();

  Future<void> save({required String fullName, required String phone}) async {
    await ref
        .read(accountDirectoryProvider)
        .update(fullName: fullName, phone: phone);
    final current = await future;
    state = AsyncData(current.copyWith(fullName: fullName, phone: phone));
  }
}

final accountProfileProvider =
    AsyncNotifierProvider<AccountProfileController, AccountProfile>(
      AccountProfileController.new,
    );
