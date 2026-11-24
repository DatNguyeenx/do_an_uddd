import 'dart:convert';

import 'package:do_an/services/routes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _error(String reason) => jsonEncode({
  'error': {
    'code': 403,
    'status': 'PERMISSION_DENIED',
    'details': [
      {'@type': 'type.googleapis.com/google.rpc.ErrorInfo', 'reason': reason},
    ],
  },
});

void main() {
  test('gửi khoá, package và SHA-1 Android không dấu hai chấm', () async {
    late http.Request sent;
    final service = RoutesService(
      apiKey: 'test-key',
      androidPackage: 'com.example.viet_di',
      androidCert: 'aa:bb:cc',
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'routes': [
              {
                'polyline': {'encodedPolyline': '_p~iF~ps|U'},
              },
            ],
          }),
          200,
        );
      }),
    );

    final result = await service.computeRoute(
      originLat: 10.8,
      originLng: 106.6,
      destinationLat: 10.7,
      destinationLng: 106.7,
      travelMode: 'WALK',
    );

    expect(result.encodedPolyline, '_p~iF~ps|U');
    expect(result.error, isNull);
    expect(sent.url, RoutesService.endpoint);
    expect(sent.headers['X-Goog-Api-Key'], 'test-key');
    expect(sent.headers['X-Android-Package'], 'com.example.viet_di');
    expect(sent.headers['X-Android-Cert'], 'AABBCC');
    final body = jsonDecode(sent.body) as Map;
    expect(body['travelMode'], 'WALK');
    expect(body.containsKey('routingPreference'), isFalse);
  });

  test('báo lỗi rõ theo reason của Google', () {
    expect(
      RoutesService.parse(403, _error('API_KEY_ANDROID_APP_BLOCKED')).error,
      contains('SHA-1'),
    );
    expect(
      RoutesService.parse(403, _error('API_KEY_SERVICE_BLOCKED')).error,
      contains('giới hạn API'),
    );
    expect(
      RoutesService.parse(403, _error('SERVICE_DISABLED')).error,
      contains('chưa được bật'),
    );
    expect(
      RoutesService.parse(403, _error('BILLING_DISABLED')).error,
      contains('thanh toán'),
    );
  });

  test('403 không có chi tiết và các mã khác', () {
    const bare =
        '{"error":{"code":403,"message":"The caller does not have permission","status":"PERMISSION_DENIED"}}';
    expect(RoutesService.parse(403, bare).error, contains('không có quyền'));
    expect(RoutesService.parse(500, 'oops').error, contains('(500)'));
    expect(
      RoutesService.parse(200, '{}').error,
      'Không tìm thấy đường đi cho phương tiện này.',
    );
  });
}
