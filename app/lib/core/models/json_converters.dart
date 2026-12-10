import 'dart:typed_data';

/// A point stored as PostGIS geography and returned as GeoJSON, WKT, or EWKB hex.
class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) {
    return other is GeoPoint &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// Reads a GeoJSON Point, `{lat, lng}`, `POINT(lng lat)`, or PostGIS EWKB hex.
GeoPoint? geoPointFromJson(Object? json) {
  if (json == null) {
    return null;
  }
  if (json is Map) {
    if (json['type'] == 'Point' && json['coordinates'] is List) {
      final coordinates = json['coordinates'] as List<dynamic>;
      if (coordinates.length >= 2 &&
          coordinates[0] is num &&
          coordinates[1] is num) {
        return GeoPoint(
          latitude: (coordinates[1] as num).toDouble(),
          longitude: (coordinates[0] as num).toDouble(),
        );
      }
    }
    final lat = json['lat'] ?? json['latitude'];
    final lng = json['lng'] ?? json['longitude'];
    if (lat is num && lng is num) {
      return GeoPoint(latitude: lat.toDouble(), longitude: lng.toDouble());
    }
  }
  if (json is String) {
    final match = RegExp(
      r'POINT\s*\(\s*(-?\d+(?:\.\d+)?)\s+(-?\d+(?:\.\d+)?)\s*\)',
      caseSensitive: false,
    ).firstMatch(json);
    if (match != null) {
      return GeoPoint(
        longitude: double.parse(match.group(1)!),
        latitude: double.parse(match.group(2)!),
      );
    }
    return _ewkbPoint(json);
  }
  return null;
}

/// Little-endian or big-endian EWKB Point, with or without an SRID.
GeoPoint? _ewkbPoint(String hex) {
  final cleaned = hex.replaceAll(RegExp(r'\s'), '');
  if (cleaned.length < 42 ||
      cleaned.length.isOdd ||
      !RegExp(r'^[0-9A-Fa-f]+$').hasMatch(cleaned)) {
    return null;
  }
  final bytes = Uint8List(cleaned.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
  }
  final endian = switch (bytes[0]) {
    0 => Endian.big,
    1 => Endian.little,
    _ => null,
  };
  if (endian == null || bytes.length < 21) {
    return null;
  }
  final data = ByteData.sublistView(bytes);
  final type = data.getUint32(1, endian);
  if ((type & 0xff) != 1) {
    return null;
  }
  final offset = (type & 0x20000000) != 0 ? 9 : 5;
  if (bytes.length < offset + 16) {
    return null;
  }
  return GeoPoint(
    longitude: data.getFloat64(offset, endian),
    latitude: data.getFloat64(offset + 8, endian),
  );
}

Object? geoPointToJson(GeoPoint? point) {
  if (point == null) {
    return null;
  }
  return {
    'type': 'Point',
    'coordinates': [point.longitude, point.latitude],
  };
}

GeoPoint geoPointRequiredFromJson(Object? json) {
  final point = geoPointFromJson(json);
  if (point == null) {
    throw const FormatException('Expected a geographic point.');
  }
  return point;
}

Object geoPointRequiredToJson(GeoPoint point) {
  return {
    'type': 'Point',
    'coordinates': [point.longitude, point.latitude],
  };
}

/// Money and rates travel as text so a price is never a binary float.
String numericFromJson(Object? json) {
  if (json == null) {
    return '0';
  }
  return json.toString();
}

Object numericToJson(String value) => value;
