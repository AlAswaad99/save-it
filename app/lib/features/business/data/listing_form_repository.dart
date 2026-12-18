import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/errors/error_messages.dart';
import 'package:save_it/core/supabase/rpc.dart';
import 'package:save_it/core/supabase/supabase_client_provider.dart';
import 'package:save_it/features/business/domain/listing_photo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CatalogChoice {
  const CatalogChoice({required this.id, required this.name});

  final int id;
  final String name;
}

class ListingDraft {
  const ListingDraft({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.tagIds,
    required this.originalFils,
    required this.discountedFils,
    required this.quantity,
    required this.reserved,
  });

  final String id;
  final String name;
  final int categoryId;
  final List<int> tagIds;
  final int originalFils;
  final int discountedFils;
  final int quantity;
  final int reserved;
}

class ListingFormSeed {
  const ListingFormSeed({
    required this.categories,
    required this.tags,
    required this.minDiscount,
    required this.date,
    this.listing,
  });

  final List<CatalogChoice> categories;
  final List<CatalogChoice> tags;
  final double minDiscount;
  final String date;
  final ListingDraft? listing;
}

class ListingSave {
  const ListingSave({
    required this.name,
    required this.categoryId,
    required this.tagIds,
    required this.originalFils,
    required this.discountedFils,
    required this.quantity,
    this.listingId,
    this.photo,
  });

  final String name;
  final int categoryId;
  final List<int> tagIds;
  final int originalFils;
  final int discountedFils;
  final int quantity;
  final String? listingId;
  final Uint8List? photo;
}

abstract class ListingFormRepository {
  Future<ListingFormSeed> load(String? listingId);

  Future<String> save(ListingSave input);

  Future<void> publish(String listingId);
}

class SupabaseListingFormRepository implements ListingFormRepository {
  SupabaseListingFormRepository(this._ref);

  final Ref _ref;

  @override
  Future<ListingFormSeed> load(String? listingId) async {
    final client = _client();
    final rules = Map<String, dynamic>.from(
      await callRpc<dynamic>(client, 'listing_rules') as Map,
    );
    final categories = await client
        .from('categories')
        .select('id, name')
        .order('sort');
    final tags = await client
        .from('dietary_tags')
        .select('id, name')
        .order('sort');
    ListingDraft? listing;
    if (listingId != null) {
      final row = await client
          .from('listings')
          .select(
            'id, name, category_id, original_price, discounted_price, quantity, quantity_reserved',
          )
          .eq('id', listingId)
          .single();
      final tagRows = await client
          .from('listing_tags')
          .select('tag_id')
          .eq('listing_id', listingId);
      listing = ListingDraft(
        id: row['id'] as String,
        name: row['name'] as String,
        categoryId: (row['category_id'] as num).toInt(),
        tagIds: [for (final tag in tagRows) (tag['tag_id'] as num).toInt()],
        originalFils: _fils(row['original_price']),
        discountedFils: _fils(row['discounted_price']),
        quantity: (row['quantity'] as num).toInt(),
        reserved: (row['quantity_reserved'] as num).toInt(),
      );
    }
    return ListingFormSeed(
      categories: _choices(categories),
      tags: _choices(tags),
      minDiscount: (rules['min_discount'] as num).toDouble(),
      date: rules['date'] as String,
      listing: listing,
    );
  }

  @override
  Future<String> save(ListingSave input) async {
    try {
      return await _write(input);
    } on PostgrestException catch (error) {
      throw exceptionFromPostgrest(error);
    }
  }

  Future<String> _write(ListingSave input) async {
    final client = _client();
    final rules = Map<String, dynamic>.from(
      await callRpc<dynamic>(client, 'listing_rules') as Map,
    );
    final restaurant = await client
        .from('restaurants')
        .select('id')
        .eq('user_id', client.auth.currentUser!.id)
        .single();
    final restaurantId = restaurant['id'] as String;
    final values = {
      'name': input.name.trim(),
      'category_id': input.categoryId,
      'original_price': _money(input.originalFils),
      'discounted_price': _money(input.discountedFils),
      'quantity': input.quantity,
      'date': rules['date'],
    };
    final String id;
    if (input.listingId == null) {
      final inserted = await client
          .from('listings')
          .insert({...values, 'restaurant_id': restaurantId, 'status': 'draft'})
          .select('id')
          .single();
      id = inserted['id'] as String;
    } else {
      id = input.listingId!;
      await client.from('listings').update(values).eq('id', id);
    }
    await client.from('listing_tags').delete().eq('listing_id', id);
    if (input.tagIds.isNotEmpty) {
      await client.from('listing_tags').insert([
        for (final tagId in input.tagIds) {'listing_id': id, 'tag_id': tagId},
      ]);
    }
    if (input.photo != null) {
      final jpg = compressListingPhoto(input.photo!);
      final path = listingPhotoName(restaurantId);
      await client.storage
          .from('listing-photos')
          .uploadBinary(
            path,
            jpg,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      await client.from('listings').update({'photo_path': path}).eq('id', id);
    }
    return id;
  }

  @override
  Future<void> publish(String listingId) async {
    await callRpc<dynamic>(
      _client(),
      'publish_listings',
      params: {
        'listing_ids': [listingId],
      },
    );
  }

  SupabaseClient _client() {
    final client = _ref.read(supabaseClientProvider);
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return client;
  }
}

List<CatalogChoice> _choices(List<Map<String, dynamic>> rows) {
  return [
    for (final row in rows)
      CatalogChoice(
        id: (row['id'] as num).toInt(),
        name: row['name'] as String,
      ),
  ];
}

int _fils(Object? value) {
  final amount = value is num ? value.toDouble() : double.parse('$value');
  return (amount * 100).round();
}

String _money(int fils) => (fils / 100).toStringAsFixed(2);

final listingFormRepositoryProvider = Provider<ListingFormRepository>(
  SupabaseListingFormRepository.new,
);

final listingFormSeedProvider = FutureProvider.autoDispose
    .family<ListingFormSeed, String?>(
      (ref, listingId) =>
          ref.watch(listingFormRepositoryProvider).load(listingId),
    );
