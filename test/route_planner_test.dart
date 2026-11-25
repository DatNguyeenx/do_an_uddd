import 'dart:async';

import 'package:do_an/screens/map_screen.dart';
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

  final Future<RouteResult> Function(TravelMode mode) handler;
  final calls = <(LatLng, LatLng, TravelMode)>[];

  @override
  Future<RouteResult> computeRoutes({
    required LatLng origin,
    required LatLng destination,
    required TravelMode mode,
  }) {
    calls.add((origin, destination, mode));
    return handler(mode);
  }
}

Future<RouteResult> _byMode(TravelMode mode) async =>
    mode == TravelMode.motorcycle
    ? RouteResult(routes: [_route(1650, 9251), _route(1804, 9672)])
    : RouteResult(routes: [_route(1728, 9251), _route(1846, 9776)]);

RoutePlanner _planner(RoutesService service) => RoutePlanner(
  service: service,
  origin: _a,
  originName: 'Điểm A',
  destination: _b,
  destinationName: 'Điểm B',
);

void main() {
  test('tải tuyến và thời gian của cả ô tô lẫn xe máy', () async {
    final service = _FakeRoutes(_byMode);
    final planner = _planner(service);

    await planner.load();

    expect(planner.loading, isFalse);
    expect(planner.routes, hasLength(2));
    expect(planner.route!.durationSeconds, 1728);
    expect(planner.durations, {
      TravelMode.driving: 1728,
      TravelMode.motorcycle: 1650,
    });
    expect(service.calls.map((c) => c.$3), [
      TravelMode.driving,
      TravelMode.motorcycle,
    ]);
  });

  test('đổi phương tiện, chọn tuyến thay thế và hoán đổi điểm', () async {
    final service = _FakeRoutes(_byMode);
    final planner = _planner(service);
    await planner.load();

    planner.selectRoute(1);
    expect(planner.route!.durationSeconds, 1846);
    planner.selectRoute(5);
    expect(planner.selected, 1);

    await planner.setMode(TravelMode.motorcycle);
    expect(planner.selected, 0);
    expect(planner.route!.durationSeconds, 1650);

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
      _FakeRoutes((mode) {
        if (first) {
          first = false;
          return slow.future;
        }
        return _byMode(mode);
      }),
    );

    final stale = planner.load();
    await planner.setMode(TravelMode.motorcycle);
    slow.complete(RouteResult(routes: [_route(1, 1)]));
    await stale;

    expect(planner.route!.durationSeconds, 1650);
  });

  test('báo lỗi khi không có tuyến', () async {
    final planner = _planner(
      _FakeRoutes((_) async => const RouteResult(error: 'Lỗi mẫu')),
    );
    await planner.load();
    expect(planner.route, isNull);
    expect(planner.error, 'Lỗi mẫu');
    expect(planner.durations, isEmpty);
  });

  test('đổi điểm đi, điểm đến rồi tải lại tuyến', () async {
    final service = _FakeRoutes(_byMode);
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

  testWidgets('bảng tuyến đường và chip phương tiện', (tester) async {
    final planner = _planner(_FakeRoutes(_byMode));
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

    expect(find.text('29 phút'), findsWidgets);
    expect(find.text('28 phút'), findsOneWidget);
    expect(find.byIcon(Icons.directions_walk), findsNothing);
    expect(find.text('Tuyến đường nhanh nhất'), findsOneWidget);

    await tester.tap(find.text('31 phút'));
    await tester.pump();
    expect(planner.selected, 1);
    expect(find.text('Tuyến đường thay thế'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.two_wheeler));
    await tester.pumpAndSettle();
    expect(planner.mode, TravelMode.motorcycle);
  });
}
