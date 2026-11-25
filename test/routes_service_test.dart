import 'dart:convert';

import 'package:do_an/services/routes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

const _origin = LatLng(10.8061, 106.6262);
const _destination = LatLng(10.7725, 106.698);

String _ok() => jsonEncode({
  'routes': [
    {
      'legs': [
        {
          'distance': {'text': '9.25 km', 'value': 9251},
          'duration': {'text': '28 phút', 'value': 1650},
        },
      ],
      'overview_polyline': {'points': '_p~iF~ps|U_ulLnnqC_mqNvxq`@'},
    },
    {
      'legs': [
        {
          'distance': {'value': 9672},
          'duration': {'value': 1804},
        },
      ],
    },
  ],
});

RoutesService _service(MockClientHandler handler) => RoutesService(
  baseUrl: 'https://goong.test',
  apiKey: 'test-key',
  client: MockClient(handler),
);

void main() {
  test('URL Goong Direction theo phương tiện, toạ độ vĩ độ,kinh độ', () {
    final uri = _service((_) async => http.Response('', 200)).buildUri(
      origin: _origin,
      destination: _destination,
      mode: TravelMode.motorcycle,
    );
    expect(uri.path, '/Direction');
    expect(uri.queryParameters, {
      'origin': '10.806100,106.626200',
      'destination': '10.772500,106.698000',
      'vehicle': 'bike',
      'alternatives': 'true',
      'api_key': 'test-key',
    });
    expect(TravelMode.driving.vehicle, 'car');
  });

  test('đọc tuyến chính và tuyến thay thế', () async {
    final result =
        await _service(
          (_) async => http.Response.bytes(utf8.encode(_ok()), 200),
        ).computeRoutes(
          origin: _origin,
          destination: _destination,
          mode: TravelMode.driving,
        );

    expect(result.error, isNull);
    expect(result.routes, hasLength(2));
    final first = result.routes.first;
    expect(first.distanceMeters, 9251);
    expect(first.durationSeconds, 1650);
    expect(first.points, const [
      LatLng(38.5, -120.2),
      LatLng(40.7, -120.95),
      LatLng(43.252, -126.453),
    ]);
    expect(result.routes.last.points, isEmpty);
  });

  test('thông báo lỗi tiếng Việt', () {
    expect(
      RoutesService.parse(200, '{"routes":[]}').error,
      'Không tìm thấy đường đi cho phương tiện này.',
    );
    expect(
      RoutesService.parse(
        403,
        '{"error":{"code":"API_KEY_INVALID","message":"x"}}',
      ).error,
      'Khoá Goong không hợp lệ.',
    );
    expect(RoutesService.parse(429, '').error, contains('hạn mức'));
    expect(RoutesService.parse(502, '<html>').error, contains('(502)'));
  });

  test('thiếu khoá hoặc mất mạng thì báo lỗi, không ném', () async {
    final noKey = RoutesService(apiKey: '');
    expect(
      (await noKey.computeRoutes(
        origin: _origin,
        destination: _destination,
        mode: TravelMode.driving,
      )).error,
      'Chưa cấu hình khoá Goong.',
    );
    final offline = _service(
      (_) async => throw http.ClientException('offline'),
    );
    final result = await offline.computeRoutes(
      origin: _origin,
      destination: _destination,
      mode: TravelMode.motorcycle,
    );
    expect(result.routes, isEmpty);
    expect(result.error, contains('Không kết nối'));
  });

  test('định dạng thời gian và quãng đường', () {
    expect(formatDuration(20), '1 phút');
    expect(formatDuration(1650), '28 phút');
    expect(formatDuration(3600), '1 giờ');
    expect(formatDuration(3900), '1 giờ 5 phút');
    expect(formatDistance(850.4), '850 m');
    expect(formatDistance(9251), '9,3 km');
    expect(formatDistance(152300), '152 km');
  });
}
