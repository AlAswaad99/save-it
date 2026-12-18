import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:save_it/features/business/listings/domain/listing_photo.dart';
import 'package:save_it/features/business/listings/presentation/category_artwork.dart';

void main() {
  test('a wide photo is resized to 1200 px and stays under 1 MB', () {
    final source = img.Image(width: 2400, height: 800);
    img.fill(source, color: img.ColorRgb8(180, 90, 40));
    final png = Uint8List.fromList(img.encodePng(source));

    final jpg = compressListingPhoto(png);
    final decoded = img.decodeJpg(jpg)!;

    expect(decoded.width, lessThanOrEqualTo(listingPhotoMaxSide));
    expect(decoded.height, lessThanOrEqualTo(listingPhotoMaxSide));
    expect(decoded.width, 1200);
    expect(jpg.length, lessThan(listingPhotoMaxBytes));
  });

  test('the photo path is the restaurant id and a jpeg name', () {
    final path = listingPhotoName('f0530000-0000-0000-0000-0000000000b1');
    expect(
      path,
      matches(
        RegExp(r'^f0530000-0000-0000-0000-0000000000b1/[0-9a-f-]{36}\.jpg$'),
      ),
    );
  });

  testWidgets('each category has its own stand-in', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            CategoryArtwork(categoryId: 1),
            CategoryArtwork(categoryId: 6),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.eco_outlined), findsOneWidget);
    expect(find.byIcon(Icons.bakery_dining_outlined), findsOneWidget);
  });
}
