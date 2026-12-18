import 'dart:typed_data';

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
