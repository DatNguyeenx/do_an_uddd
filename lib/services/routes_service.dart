import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../config/map_config.dart';

enum TravelMode {
  driving('routed-car'),
  motorcycle('routed-car'),
  walking('routed-foot');

  const TravelMode(this.profile);

  final String profile;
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
  RoutesService({http.Client? client, this.baseUrl = MapConfig.osrmBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri buildUri({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
    bool withGeometry = true,
  }) {
    String point(LatLng p) =>
        '${p.longitude.toStringAsFixed(6)},${p.latitude.toStringAsFixed(6)}';
    return Uri.parse(
      '$baseUrl/${mode.profile}/route/v1/driving/'
      '${point(origin)};${point(destination)}',
    ).replace(
      queryParameters: withGeometry
          ? {
              'overview': 'full',
              'geometries': 'geojson',
              'alternatives': 'true',
            }
          : {'overview': 'false'},
    );
  }

  Future<RouteResult> computeRoutes({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
    bool withGeometry = true,
  }) async {
    try {
      final response = await _client
          .get(
            buildUri(
              origin: origin,
              destination: destination,
              mode: mode,
              withGeometry: withGeometry,
            ),
            headers: {'User-Agent': MapConfig.userAgent},
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        debugPrint('OSRM ${response.statusCode}: ${response.body}');
      }
      return parse(response.statusCode, response.body);
    } catch (e) {
      debugPrint('OSRM lỗi kết nối: $e');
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
    final code = data is Map ? data['code'] : null;
    if (statusCode == 200 && code == 'Ok') {
      final routes = <RouteOption>[];
      for (final route in (data as Map)['routes'] as List? ?? const []) {
        if (route is! Map) continue;
        final coordinates = route['geometry'] is Map
            ? route['geometry']['coordinates']
            : null;
        routes.add(
          RouteOption(
            points: [
              if (coordinates is List)
                for (final c in coordinates)
                  if (c is List && c.length >= 2)
                    LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
            ],
            distanceMeters: (route['distance'] as num? ?? 0).toDouble(),
            durationSeconds: (route['duration'] as num? ?? 0).toDouble(),
          ),
        );
      }
      if (routes.isNotEmpty) return RouteResult(routes: routes);
    }
    if (code == 'NoRoute' || (statusCode == 200 && code == 'Ok')) {
      return const RouteResult(
        error: 'Không tìm thấy đường đi cho phương tiện này.',
      );
    }
    if (code == 'NoSegment') {
      return const RouteResult(
        error: 'Điểm đi hoặc điểm đến nằm quá xa đường giao thông.',
      );
    }
    if (statusCode == 429) {
      return const RouteResult(
        error: 'Dịch vụ chỉ đường đang quá tải, vui lòng thử lại sau.',
      );
    }
    return RouteResult(
      error: 'Không tải được đường đi ($statusCode). Vui lòng thử lại.',
    );
  }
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
