import 'dart:convert';

import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/screens/route_point_picker.dart';
import 'package:do_an/services/geocoding_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

class _FakeGeocoding extends GeocodingService {
  final queries = <String>[];

  @override
  Future<List<PlaceSuggestion>?> autocomplete(
    String input, {
    LatLng? near,
  }) async {
    queries.add(input);
    return const [
      PlaceSuggestion(placeId: 'p1', name: 'Hồ Hoàn Kiếm', detail: 'Hà Nội'),
    ];
  }

  @override
  Future<RoutePoint?> detail(PlaceSuggestion suggestion) async => RoutePoint(
    name: suggestion.name,
    detail: suggestion.detail,
    point: const LatLng(21.0287, 105.8524),
  );
}

class _FakeLocation extends LocationService {
  const _FakeLocation(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> current() async => result;
}

Future<RoutePoint?> _open(
  WidgetTester tester, {
  GeocodingService? geocoding,
  LocationService location = const _FakeLocation(
    LocationResult(point: LatLng(10.8, 106.7)),
  ),
  required Future<void> Function() interact,
}) async {
  RoutePoint? picked;
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => PlaceProvider(),
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await Navigator.push<RoutePoint>(
                context,
                MaterialPageRoute(
                  builder: (_) => RoutePointPicker(
                    hint: 'Chọn điểm đến',
                    geocoding: geocoding ?? _FakeGeocoding(),
                    location: location,
                    debounce: Duration.zero,
                  ),
                ),
              );
            },
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
  await interact();
  await tester.pumpAndSettle();
  return picked;
}

void main() {
  test('Goong AutoComplete và Detail: URL có khoá, đọc kết quả', () async {
    final requests = <Uri>[];
    final service = GeocodingService(
      baseUrl: 'https://goong.test',
      apiKey: 'test-key',
      client: MockClient((request) async {
        requests.add(request.url);
        final body = request.url.path.endsWith('AutoComplete')
            ? {
                'predictions': [
                  {
                    'place_id': 'abc',
                    'description': 'Nhà thờ Đức Bà, Quận 1',
                    'structured_formatting': {
                      'main_text': 'Nhà thờ Đức Bà',
                      'secondary_text': 'Quận 1, Hồ Chí Minh',
                    },
                  },
                  {'description': 'thiếu place_id'},
                ],
              }
            : {
                'result': {
                  'geometry': {
                    'location': {'lat': 10.7797, 'lng': 106.699},
                  },
                },
              };
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }),
    );

    final suggestions = await service.autocomplete(
      'nha tho duc ba',
      near: const LatLng(10.8, 106.6),
    );
    expect(suggestions, hasLength(1));
    expect(suggestions!.first.name, 'Nhà thờ Đức Bà');
    expect(suggestions.first.detail, 'Quận 1, Hồ Chí Minh');
    expect(requests.first.path, '/Place/AutoComplete');
    expect(requests.first.queryParameters['api_key'], 'test-key');
    expect(requests.first.queryParameters['location'], '10.800000,106.600000');

    final point = await service.detail(suggestions.first);
    expect(requests.last.path, '/Place/Detail');
    expect(requests.last.queryParameters['place_id'], 'abc');
    expect(point!.point, const LatLng(10.7797, 106.699));
    expect(point.name, 'Nhà thờ Đức Bà');
  });

  test('Goong lỗi hoặc thiếu khoá trả về null', () async {
    final failing = GeocodingService(
      apiKey: 'k',
      client: MockClient((_) async => http.Response('', 403)),
    );
    expect(await failing.autocomplete('abc'), isNull);
    expect(await GeocodingService(apiKey: '').autocomplete('abc'), isNull);
  });

  testWidgets('chọn địa danh trong app khi gõ không dấu', (tester) async {
    final picked = await _open(
      tester,
      interact: () async {
        await tester.enterText(find.byType(TextField), 'ha long');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Vịnh Hạ Long'));
      },
    );
    expect(picked?.name, 'Vịnh Hạ Long');
  });

  testWidgets('gợi ý Goong hiện khi gõ và chọn được', (tester) async {
    final geocoding = _FakeGeocoding();
    final picked = await _open(
      tester,
      geocoding: geocoding,
      interact: () async {
        await tester.enterText(find.byType(TextField), 'hồ gươm');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hồ Hoàn Kiếm'));
      },
    );
    expect(geocoding.queries, ['hồ gươm']);
    expect(picked?.point, const LatLng(21.0287, 105.8524));
  });

  testWidgets('dùng vị trí hiện tại', (tester) async {
    final picked = await _open(
      tester,
      interact: () => tester.tap(find.text('Vị trí của bạn')),
    );
    expect(picked?.name, 'Vị trí của bạn');
    expect(picked?.point, const LatLng(10.8, 106.7));
  });

  testWidgets('báo lỗi khi không lấy được vị trí', (tester) async {
    final picked = await _open(
      tester,
      location: const _FakeLocation(
        LocationResult(error: 'Ứng dụng chưa được cấp quyền vị trí.'),
      ),
      interact: () => tester.tap(find.text('Vị trí của bạn')),
    );
    expect(picked, isNull);
    expect(find.text('Ứng dụng chưa được cấp quyền vị trí.'), findsOneWidget);
  });
}
