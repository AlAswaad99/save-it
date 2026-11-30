/// Public Storage URL for an object path such as `restaurant-logos/logo.jpg`.
///
/// A path that is already an http(s) URL is returned unchanged. An empty
/// project URL leaves the path unresolved so the caller can show a placeholder.
String? publicObjectUrl({
  required String supabaseUrl,
  required String bucket,
  required String? path,
}) {
  if (path == null || path.isEmpty) {
    return null;
  }
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return path;
  }
  if (supabaseUrl.isEmpty) {
    return null;
  }
  final base = supabaseUrl.endsWith('/')
      ? supabaseUrl.substring(0, supabaseUrl.length - 1)
      : supabaseUrl;
  final object = path
      .split('/')
      .where((part) => part.isNotEmpty)
      .map(Uri.encodeComponent)
      .join('/');
  return '$base/storage/v1/object/public/$bucket/$object';
}
