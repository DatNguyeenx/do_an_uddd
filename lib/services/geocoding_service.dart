import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../config/map_config.dart';

class RoutePoint {
  const RoutePoint({required this.name, required this.point, this.detail});

  final String name;
  final String? detail;
  final LatLng point;
}

class GeocodingService {
  GeocodingService({
    http.Client? client,
    this.baseUrl = MapConfig.nominatimBaseUrl,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri buildUri(String query) => Uri.parse('$baseUrl/search').replace(
    queryParameters: {
      'q': query,
      'format': 'jsonv2',
      'countrycodes': 'vn',
      'accept-language': 'vi',
      'limit': '8',
    },
  );

  Future<List<RoutePoint>?> search(String query) async {
    try {
      final response = await _client
          .get(buildUri(query), headers: {'User-Agent': MapConfig.userAgent})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        debugPrint('Nominatim ${response.statusCode}: ${response.body}');
        return null;
      }
      return parse(utf8.decode(response.bodyBytes));
    } catch (e) {
      debugPrint('Nominatim lỗi kết nối: $e');
      return null;
    }
  }

  static List<RoutePoint> parse(String body) {
    final data = jsonDecode(body);
    if (data is! List) return const [];
    final results = <RoutePoint>[];
    for (final item in data) {
      if (item is! Map) continue;
      final lat = double.tryParse('${item['lat']}');
      final lon = double.tryParse('${item['lon']}');
      if (lat == null || lon == null) continue;
      final display = '${item['display_name'] ?? ''}';
      final parts = display.split(', ');
      final name = '${item['name'] ?? ''}'.trim();
      results.add(
        RoutePoint(
          name: name.isNotEmpty ? name : parts.first,
          detail:
              (name.isNotEmpty && parts.first == name ? parts.skip(1) : parts)
                  .join(', '),
          point: LatLng(lat, lon),
        ),
      );
    }
    return results;
  }
}

class LocationResult {
  const LocationResult({this.point, this.error});

  final LatLng? point;
  final String? error;
}

class LocationService {
  const LocationService();

  Future<LocationResult> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(error: 'Hãy bật định vị (GPS) trên máy.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          error: 'Ứng dụng chưa được cấp quyền vị trí.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult(
        point: LatLng(position.latitude, position.longitude),
      );
    } catch (e) {
      debugPrint('Lỗi lấy vị trí: $e');
      return const LocationResult(error: 'Không lấy được vị trí hiện tại.');
    }
  }
}
