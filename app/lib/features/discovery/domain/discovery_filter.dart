/// What Explore sends to `nearby_restaurants`. The sheet fills this in T06.3.
class DiscoveryFilter {
  const DiscoveryFilter({
    this.categoryId,
    this.tagIds = const [],
    this.query = '',
  });

  final int? categoryId;
  final List<int> tagIds;
  final String query;

  bool get isOpen =>
      query.trim().isNotEmpty || categoryId != null || tagIds.isNotEmpty;

  DiscoveryFilter copyWith({
    int? categoryId,
    List<int>? tagIds,
    String? query,
    bool clearCategory = false,
  }) {
    return DiscoveryFilter(
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      tagIds: tagIds ?? this.tagIds,
      query: query ?? this.query,
    );
  }
}
