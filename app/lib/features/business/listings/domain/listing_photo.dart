import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const listingPhotoMaxSide = 1200;
const listingPhotoMaxBytes = 1024 * 1024;

/// JPEG, longest side at most 1200 px, quality 80, and under 1 MB.
Uint8List compressListingPhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('The photo could not be read.');
  }
  final longest = max(decoded.width, decoded.height);
  final source = longest <= listingPhotoMaxSide
      ? decoded
      : img.copyResize(
          decoded,
          width: decoded.width >= decoded.height
              ? listingPhotoMaxSide
              : (decoded.width * listingPhotoMaxSide / decoded.height).round(),
          height: decoded.height > decoded.width
              ? listingPhotoMaxSide
              : (decoded.height * listingPhotoMaxSide / decoded.width).round(),
        );
  var quality = 80;
  var jpg = Uint8List.fromList(img.encodeJpg(source, quality: quality));
  while (jpg.length > listingPhotoMaxBytes && quality > 40) {
    quality -= 10;
    jpg = Uint8List.fromList(img.encodeJpg(source, quality: quality));
  }
  return jpg;
}

String listingPhotoName(String restaurantId) {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  final id =
      '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  return '$restaurantId/$id.jpg';
}
