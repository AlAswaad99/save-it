import 'package:save_it/features/profile/data/account_directory.dart';
import 'package:save_it/features/profile/domain/account_profile.dart';

class MemoryAccountDirectory implements AccountDirectory {
  MemoryAccountDirectory(this.profile);

  AccountProfile profile;
  String? savedName;
  String? savedPhone;

  @override
  Future<AccountProfile> load() async => profile;

  @override
  Future<void> update({required String fullName, required String phone}) async {
    savedName = fullName;
    savedPhone = phone;
    profile = profile.copyWith(fullName: fullName, phone: phone);
  }
}
