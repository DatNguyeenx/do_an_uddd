import 'dart:math' as math;

import '../models/place.dart';

const _earthRadiusKm = 6371.0;

/// Khoảng cách theo đường chim bay (công thức Haversine), đơn vị km.
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.min(1, math.sqrt(a)));
}

double? distanceToPlace(Place place, double lat, double lng) =>
    place.hasCoordinates ? haversineKm(lat, lng, place.lat!, place.lng!) : null;

/// "850 m", "12,3 km", "1.580 km".
String formatDistance(double km) {
  final meters = (km * 1000).round();
  if (meters < 1000) return '$meters m';
  if (km < 99.95) return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  final whole = km.round().toString();
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '$grouped km';
}

/// Sắp từ gần đến xa; địa danh không có toạ độ xếp cuối, giữ thứ tự cũ.
List<Place> sortByDistance(List<Place> places, double lat, double lng) {
  final indexed = [
    for (var i = 0; i < places.length; i++)
      (i, places[i], distanceToPlace(places[i], lat, lng)),
  ];
  indexed.sort((a, b) {
    final da = a.$3, db = b.$3;
    if (da == null && db == null) return a.$1.compareTo(b.$1);
    if (da == null) return 1;
    if (db == null) return -1;
    final byDistance = da.compareTo(db);
    return byDistance != 0 ? byDistance : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}
