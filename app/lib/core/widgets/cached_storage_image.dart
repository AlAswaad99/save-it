import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:save_it/core/config/env.dart';
import 'package:save_it/core/storage/public_object_url.dart';

class CachedStorageImage extends ConsumerWidget {
  const CachedStorageImage({
    required this.bucket,
    required this.path,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String bucket;
  final String? path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = publicObjectUrl(
      supabaseUrl: ref.watch(envProvider).supabaseUrl,
      bucket: bucket,
      path: path,
    );
    if (url == null) {
      return const SizedBox.shrink();
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (context, imageUrl) => const SizedBox.shrink(),
      errorWidget: (context, imageUrl, error) => const SizedBox.shrink(),
    );
  }
}
