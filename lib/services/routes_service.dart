import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../config/map_config.dart';

enum TravelMode {
  driving('car'),
  motorcycle('bike');

  const TravelMode(this.vehicle);

  final String vehicle;
}

class RouteOption {
  const RouteOption({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
}

class RouteResult {
  const RouteResult({this.routes = const [], this.error});

  final List<RouteOption> routes;
  final String? error;
}

class RoutesService {
  RoutesService({
    http.Client? client,
    this.baseUrl = MapConfig.restBaseUrl,
    this.apiKey = MapConfig.apiKey,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final String apiKey;

  Uri buildUri({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
  }) {
    String point(LatLng p) =>
        '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}';
    return Uri.parse('$baseUrl/Direction').replace(
      queryParameters: {
        'origin': point(origin),
        'destination': point(destination),
        'vehicle': mode.vehicle,
        'alternatives': 'true',
        'api_key': apiKey,
      },
    );
  }

  Future<RouteResult> computeRoutes({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
  }) async {
    if (apiKey.isEmpty) {
      return const RouteResult(error: 'Chưa cấu hình khoá Goong.');
    }
    try {
      final response = await _client
          .get(buildUri(origin: origin, destination: destination, mode: mode))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        debugPrint('Goong Direction ${response.statusCode}: ${response.body}');
      }
      return parse(response.statusCode, utf8.decode(response.bodyBytes));
    } catch (e) {
      debugPrint('Goong Direction lỗi kết nối: $e');
      return const RouteResult(
        error: 'Không kết nối được dịch vụ chỉ đường. Vui lòng thử lại.',
      );
    }
  }

  static RouteResult parse(int statusCode, String body) {
    Object? data;
    try {
      data = jsonDecode(body);
    } catch (_) {}
    if (statusCode == 200 && data is Map) {
      final routes = <RouteOption>[];
      for (final route in data['routes'] as List? ?? const []) {
        if (route is! Map) continue;
        final legs = route['legs'];
        if (legs is! List || legs.isEmpty) continue;
        var distance = 0.0;
        var duration = 0.0;
        for (final leg in legs) {
          distance += _value(leg, 'distance');
          duration += _value(leg, 'duration');
        }
        final overview = route['overview_polyline'];
        final encoded = overview is Map ? overview['points'] : null;
        routes.add(
          RouteOption(
            points: encoded is String ? decodePolyline(encoded) : const [],
            distanceMeters: distance,
            durationSeconds: duration,
          ),
        );
      }
      if (routes.isNotEmpty) return RouteResult(routes: routes);
      return const RouteResult(
        error: 'Không tìm thấy đường đi cho phương tiện này.',
      );
    }
    final error = data is Map ? data['error'] : null;
    final code = error is Map ? error['code'] : null;
    if (code == 'API_KEY_INVALID' || statusCode == 401 || statusCode == 403) {
      return const RouteResult(error: 'Khoá Goong không hợp lệ.');
    }
    if (statusCode == 429) {
      return const RouteResult(
        error: 'Đã vượt hạn mức chỉ đường Goong, vui lòng thử lại sau.',
      );
    }
    return RouteResult(
      error: 'Không tải được đường đi ($statusCode). Vui lòng thử lại.',
    );
  }

  static double _value(Object? leg, String key) {
    final item = leg is Map ? leg[key] : null;
    final value = item is Map ? item['value'] : null;
    return value is num ? value.toDouble() : 0;
  }
}

List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;
  int next() {
    var result = 0;
    var shift = 0;
    int byte;
    do {
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20 && index < encoded.length);
    return (result & 1) != 0 ? ~(result >> 1) : result >> 1;
  }

  while (index < encoded.length) {
    lat += next();
    if (index >= encoded.length) break;
    lng += next();
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

String formatDuration(double seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 1) return '1 phút';
  if (minutes < 60) return '$minutes phút';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours giờ' : '$hours giờ $rest phút';
}

String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  final km = meters / 1000;
  final text = km >= 100 ? km.round().toString() : km.toStringAsFixed(1);
  return '${text.replaceAll('.', ',')} km';
}
