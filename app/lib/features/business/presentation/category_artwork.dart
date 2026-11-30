import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_colors.dart';

/// A listing photo, or a stand-in that differs by category when there is none.
class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({
    required this.categoryId,
    this.bytes,
    this.imageUrl,
    this.size = 72,
    super.key,
  });

  final int? categoryId;
  final Uint8List? bytes;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final child = bytes != null
        ? Image.memory(bytes!, fit: BoxFit.cover, width: size, height: size)
        : imageUrl != null && imageUrl!.isNotEmpty
        ? Image.network(imageUrl!, fit: BoxFit.cover, width: size, height: size)
        : Icon(_iconFor(categoryId), color: AppColors.primaryText, size: 32);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: AppColors.skeleton,
        child: SizedBox(width: size, height: size, child: child),
      ),
    );
  }
}

IconData _iconFor(int? categoryId) {
  return switch (categoryId) {
    1 => Icons.eco_outlined,
    2 => Icons.restaurant_outlined,
    3 => Icons.cake_outlined,
    4 => Icons.local_cafe_outlined,
    5 => Icons.lunch_dining_outlined,
    6 => Icons.bakery_dining_outlined,
    7 => Icons.child_care_outlined,
    _ => Icons.fastfood_outlined,
  };
}
