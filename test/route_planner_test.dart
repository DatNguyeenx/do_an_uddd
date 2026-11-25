import 'dart:async';
import 'dart:convert';

import 'package:do_an/screens/map_screen.dart';
import 'package:do_an/services/map_style.dart';
import 'package:do_an/services/route_planner.dart';
import 'package:do_an/services/routes_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

const _a = LatLng(10.8, 106.6);
const _b = LatLng(10.7, 106.7);

RouteOption _route(double seconds, double meters) => RouteOption(
  points: const [_a, _b],
  distanceMeters: meters,
  durationSeconds: seconds,
);

class _FakeRoutes extends RoutesService {
  _FakeRoutes(this.handler);

  final Future<RouteResult> Function(TravelMode mode, bool withGeometry)
  handler;
  final calls = <(LatLng, LatLng, TravelMode, bool)>[];

  @override
  Future<RouteResult> computeRoutes({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
    bool withGeometry = true,
  }) {
    calls.add((origin, destination, mode, withGeometry));
    return handler(mode, withGeometry);
  }
}

Future<RouteResult> _byProfile(TravelMode mode, bool withGeometry) async =>
    mode == TravelMode.walking
    ? RouteResult(routes: [_route(7800, 9500)])
    : RouteResult(routes: [_route(1080, 9739), _route(1320, 10285)]);

RoutePlanner _planner(RoutesService service) => RoutePlanner(
  service: service,
  origin: _a,
  originName: 'Điểm A',
  destination: _b,
  destinationName: 'Điểm B',
);

void main() {
  test(
    'tải tuyến của phương tiện đang chọn và thời gian các phương tiện khác',
    () async {
      final service = _FakeRoutes(_byProfile);
      final planner = _planner(service);

      await planner.load();

      expect(planner.loading, isFalse);
      expect(planner.routes, hasLength(2));
      expect(planner.route!.durationSeconds, 1080);
      expect(planner.durations, {
        TravelMode.driving: 1080,
        TravelMode.motorcycle: 1080,
        TravelMode.walking: 7800,
      });
      expect(service.calls, hasLength(2));
      expect(service.calls.first.$4, isTrue);
      expect(service.calls.last.$3, TravelMode.walking);
      expect(service.calls.last.$4, isFalse);
    },
  );

  test('đổi phương tiện, chọn tuyến thay thế và hoán đổi điểm', () async {
    final service = _FakeRoutes(_byProfile);
    final planner = _planner(service);
    await planner.load();

    planner.selectRoute(1);
    expect(planner.route!.durationSeconds, 1320);
    planner.selectRoute(5);
    expect(planner.selected, 1);

    await planner.setMode(TravelMode.walking);
    expect(planner.selected, 0);
    expect(planner.route!.durationSeconds, 7800);

    await planner.swap();
    expect(planner.origin, _b);
    expect(planner.originName, 'Điểm B');
    expect(planner.destinationName, 'Điểm A');
    expect(service.calls.last.$1, _b);
  });

  test('bỏ qua kết quả cũ khi đã gửi yêu cầu mới', () async {
    final slow = Completer<RouteResult>();
    var first = true;
    final planner = _planner(
      _FakeRoutes((mode, withGeometry) {
        if (first && withGeometry) {
          first = false;
          return slow.future;
        }
        return _byProfile(mode, withGeometry);
      }),
    );

    final stale = planner.load();
    await planner.setMode(TravelMode.walking);
    slow.complete(RouteResult(routes: [_route(1, 1)]));
    await stale;

    expect(planner.route!.durationSeconds, 7800);
  });

  test('báo lỗi khi không có tuyến', () async {
    final planner = _planner(
      _FakeRoutes((_, _) async => const RouteResult(error: 'Lỗi mẫu')),
    );
    await planner.load();
    expect(planner.route, isNull);
    expect(planner.error, 'Lỗi mẫu');
    expect(planner.durations, isEmpty);
  });

  test('style hiện tên tiếng Việt nhưng giữ nguyên số hiệu đường', () {
    final style = localizeStyle({
      'layers': [
        {
          'id': 'place',
          'layout': {
            'text-field': [
              'coalesce',
              ['get', 'name_en'],
              ['get', 'name'],
            ],
          },
        },
        {
          'id': 'shield',
          'layout': {'text-field': '{ref}'},
        },
        {'id': 'water', 'paint': <String, dynamic>{}},
      ],
    });
    final layers = style['layers'] as List;
    expect(
      jsonEncode(layers[0]['layout']['text-field']),
      jsonEncode(vietnameseName),
    );
    expect(layers[1]['layout']['text-field'], '{ref}');
  });

  testWidgets('bảng tuyến đường và chip phương tiện', (tester) async {
    final planner = _planner(_FakeRoutes(_byProfile));
    await planner.load();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: planner,
            builder: (_, _) => Column(
              children: [
                TravelModeBar(planner: planner),
                Expanded(child: RouteSheet(planner: planner)),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('18 phút'), findsWidgets);
    expect(find.text('2 giờ 10 phút'), findsOneWidget);
    expect(find.text('Tuyến đường nhanh nhất'), findsOneWidget);
    expect(find.text('Điểm B'), findsNothing);

    await tester.tap(find.text('22 phút'));
    await tester.pump();
    expect(planner.selected, 1);
    expect(find.text('Tuyến đường thay thế'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.two_wheeler));
    await tester.pumpAndSettle();
    expect(planner.mode, TravelMode.motorcycle);
    expect(find.textContaining('ước tính'), findsNothing);
    expect(find.textContaining('OSRM'), findsNothing);
  });

  test('đổi điểm đi, điểm đến rồi tải lại tuyến', () async {
    final service = _FakeRoutes(_byProfile);
    final planner = _planner(service);
    const c = LatLng(21.0, 105.8);

    await planner.setDestination(c, 'Hồ Gươm');
    expect(planner.destinationName, 'Hồ Gươm');
    expect(service.calls.last.$2, c);

    await planner.setOrigin(_b, 'Điểm B');
    expect(planner.origin, _b);
    expect(service.calls.last.$1, _b);
    expect(planner.route, isNotNull);
  });
}
