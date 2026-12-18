import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/features/business/listings/data/supabase_listing_form_repository.dart';
import 'package:save_it/features/business/listings/domain/listing_form_repository.dart';

final listingFormSeedProvider = FutureProvider.autoDispose
    .family<ListingFormSeed, String?>(
      (ref, listingId) =>
          ref.watch(listingFormRepositoryProvider).load(listingId),
    );

final publishListingProvider = Provider<Future<void> Function(ListingSave)>((
  ref,
) {
  final repository = ref.watch(listingFormRepositoryProvider);
  return (draft) async {
    final id = await repository.save(draft);
    await repository.publish(id);
  };
});
