import 'package:flutter_test/flutter_test.dart';
import 'package:save_it/core/storage/public_object_url.dart';

void main() {
  test('an object path becomes a public storage URL', () {
    expect(
      publicObjectUrl(
        supabaseUrl: 'https://example.supabase.co/',
        bucket: 'restaurant-logos',
        path: 'olive/logo.jpg',
      ),
      'https://example.supabase.co/storage/v1/object/public/restaurant-logos/olive/logo.jpg',
    );
  });

  test('a full URL is left as it is', () {
    expect(
      publicObjectUrl(
        supabaseUrl: 'https://example.supabase.co',
        bucket: 'restaurant-logos',
        path: 'https://cdn.example/logo.jpg',
      ),
      'https://cdn.example/logo.jpg',
    );
  });

  test('a missing project URL does not invent a host', () {
    expect(
      publicObjectUrl(
        supabaseUrl: '',
        bucket: 'listing-photos',
        path: 'olive/box.jpg',
      ),
      isNull,
    );
  });
}
