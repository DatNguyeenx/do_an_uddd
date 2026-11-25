import 'dart:convert';

import 'package:do_an/services/routes_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

const _origin = LatLng(10.8061, 106.6262);
const _destination = LatLng(10.7725, 106.698);

String _ok() => jsonEncode({
  'code': 'Ok',
  'routes': [
    {
      'distance': 9739,
      'duration': 1080,
      'geometry': {
        'coordinates': [
          [106.6262, 10.8061],
          [106.698, 10.7725],
        ],
      },
    },
    {'distance': 10285.5, 'duration': 1320.4},
  ],
});

void main() {
  test('URL OSRM theo từng phương tiện, toạ độ dạng kinh độ,vĩ độ', () {
    final service = RoutesService(baseUrl: 'https://osrm.test');
    final car = service.buildUri(
      origin: _origin,
      destination: _destination,
      mode: TravelMode.motorcycle,
    );
    expect(
      car.path,
      '/routed-car/route/v1/driving/106.626200,10.806100;106.698000,10.772500',
    );
    expect(car.queryParameters, {
      'overview': 'full',
      'geometries': 'geojson',
      'alternatives': 'true',
    });
    final foot = service.buildUri(
      origin: _origin,
      destination: _destination,
      mode: TravelMode.walking,
      withGeometry: false,
    );
    expect(foot.path, startsWith('/routed-foot/'));
    expect(foot.queryParameters, {'overview': 'false'});
  });

  test('đọc tuyến chính, tuyến thay thế và gửi User-Agent', () async {
    late http.Request sent;
    final service = RoutesService(
      baseUrl: 'https://osrm.test',
      client: MockClient((request) async {
        sent = request;
        return http.Response(_ok(), 200);
      }),
    );

    final result = await service.computeRoutes(
      origin: _origin,
      destination: _destination,
      mode: TravelMode.driving,
    );

    expect(sent.headers['User-Agent'], contains('VietDi'));
    expect(result.error, isNull);
    expect(result.routes, hasLength(2));
    final first = result.routes.first;
    expect(first.points.first, _origin);
    expect(first.points.last, _destination);
    expect(first.distanceMeters, 9739);
    expect(first.durationSeconds, 1080);
    expect(result.routes.last.points, isEmpty);
  });

  test('thông báo lỗi tiếng Việt theo mã OSRM và HTTP', () {
    expect(
      RoutesService.parse(200, '{"code":"NoRoute","routes":[]}').error,
      'Không tìm thấy đường đi cho phương tiện này.',
    );
    expect(
      RoutesService.parse(400, '{"code":"NoSegment"}').error,
      contains('quá xa đường'),
    );
    expect(RoutesService.parse(429, '').error, contains('quá tải'));
    expect(RoutesService.parse(502, '<html>').error, contains('(502)'));
  });

  test('mất mạng trả về thông báo, không ném lỗi', () async {
    final service = RoutesService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final result = await service.computeRoutes(
      origin: _origin,
      destination: _destination,
      mode: TravelMode.walking,
    );
    expect(result.routes, isEmpty);
    expect(result.error, contains('Không kết nối'));
  });

  test('định dạng thời gian và quãng đường', () {
    expect(formatDuration(20), '1 phút');
    expect(formatDuration(1080), '18 phút');
    expect(formatDuration(3600), '1 giờ');
    expect(formatDuration(3900), '1 giờ 5 phút');
    expect(formatDistance(850.4), '850 m');
    expect(formatDistance(9739), '9,7 km');
    expect(formatDistance(152300), '152 km');
  });
}
