import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/maps_config.dart';

class RouteResult {
  const RouteResult({this.encodedPolyline, this.error});

  final String? encodedPolyline;
  final String? error;
}

class RoutesService {
  RoutesService({
    http.Client? client,
    this.apiKey = MapsConfig.apiKey,
    this.androidPackage = MapsConfig.androidPackage,
    this.androidCert = MapsConfig.androidCertSha1,
  }) : _client = client ?? http.Client();

  static final endpoint = Uri.parse(
    'https://routes.googleapis.com/directions/v2:computeRoutes',
  );

  final http.Client _client;
  final String apiKey;
  final String androidPackage;
  final String androidCert;

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'X-Goog-Api-Key': apiKey,
    'X-Goog-FieldMask':
        'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
    'X-Android-Package': androidPackage,
    'X-Android-Cert': androidCert.replaceAll(':', '').toUpperCase(),
  };

  Future<RouteResult> computeRoute({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
    required String travelMode,
  }) async {
    final body = jsonEncode({
      'origin': _waypoint(originLat, originLng),
      'destination': _waypoint(destinationLat, destinationLng),
      'travelMode': travelMode,
      if (travelMode != 'WALK') 'routingPreference': 'TRAFFIC_AWARE',
    });
    final response = await _client
        .post(endpoint, headers: headers, body: body)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      debugPrint('Routes API ${response.statusCode}: ${response.body}');
    }
    return parse(response.statusCode, response.body);
  }

  static Map<String, Object> _waypoint(double lat, double lng) => {
    'location': {
      'latLng': {'latitude': lat, 'longitude': lng},
    },
  };

  static RouteResult parse(int statusCode, String body) {
    Object? data;
    try {
      data = jsonDecode(body);
    } catch (_) {}
    if (statusCode == 200) {
      final routes = data is Map ? data['routes'] : null;
      final first = routes is List && routes.isNotEmpty ? routes.first : null;
      final line = first is Map ? first['polyline'] : null;
      final polyline = line is Map ? line['encodedPolyline'] : null;
      if (polyline is String && polyline.isNotEmpty) {
        return RouteResult(encodedPolyline: polyline);
      }
      return const RouteResult(
        error: 'Không tìm thấy đường đi cho phương tiện này.',
      );
    }
    final error = data is Map ? data['error'] : null;
    return RouteResult(
      error: messageFor(statusCode, error is Map ? error : const {}),
    );
  }

  static String messageFor(int statusCode, Map error) {
    final reason = _reason(error);
    final message = '${error['message'] ?? ''}';
    switch (reason) {
      case 'API_KEY_ANDROID_APP_BLOCKED':
        return 'Khoá Maps chưa cho phép ứng dụng này (package hoặc SHA-1 không khớp) (403).';
      case 'API_KEY_SERVICE_BLOCKED':
        return 'Khoá Maps chưa được phép gọi Routes API, cần thêm Routes API vào giới hạn API của khoá (403).';
      case 'SERVICE_DISABLED':
        return 'Routes API chưa được bật trong dự án Google Cloud (403).';
      case 'BILLING_DISABLED':
        return 'Dự án Google Cloud chưa bật thanh toán nên không dùng được Routes API (403).';
      case 'API_KEY_INVALID':
        return 'Khoá Maps không hợp lệ (400).';
    }
    if (message.contains('API key not valid')) {
      return 'Khoá Maps không hợp lệ ($statusCode).';
    }
    if (statusCode == 403) {
      return 'Khoá Maps không có quyền dùng Routes API (403). Kiểm tra Routes API đã bật và nằm trong giới hạn API của khoá.';
    }
    if (statusCode == 429) {
      return 'Đã vượt hạn mức Routes API, vui lòng thử lại sau (429).';
    }
    return 'Không tải được đường đi ($statusCode). Kiểm tra cấu hình Routes API.';
  }

  static String? _reason(Map error) {
    final details = error['details'];
    if (details is! List) return null;
    for (final detail in details) {
      if (detail is Map && detail['reason'] is String) {
        return detail['reason'] as String;
      }
    }
    return null;
  }
}
