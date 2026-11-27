import 'package:do_an/data/places_data.dart';
import 'package:do_an/provider/account_provider.dart';
import 'package:do_an/provider/checkin_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/profile_provider.dart';
import 'package:do_an/screens/auth/login_page.dart';
import 'package:do_an/screens/checkin_page.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Chữ dành cho bản demo (dữ liệu trong bộ nhớ) không hiện khi dùng Firebase.
Future<void> _pump(WidgetTester tester, Widget home, {required bool firebase}) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final checkIns = CheckInProvider()..add(samplePlaces.first, '');
  return tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<RemoteStore?>.value(
          value: firebase ? FirestoreStore(FakeFirebaseFirestore()) : null,
        ),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => PlaceProvider()),
        ChangeNotifierProvider.value(value: checkIns),
      ],
      child: MaterialApp(home: home),
    ),
  );
}

void main() {
  for (final firebase in [false, true]) {
    final mode = firebase ? 'Firebase' : 'demo';

    testWidgets('màn Đăng nhập ($mode)', (tester) async {
      await _pump(tester, const LoginPage(), firebase: firebase);
      expect(
        find.textContaining('Tài khoản demo'),
        firebase ? findsNothing : findsOneWidget,
      );
    });

    testWidgets('lịch sử check-in ($mode)', (tester) async {
      await _pump(tester, const CheckInPage(), firebase: firebase);
      await tester.tap(find.text('Lịch sử'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('chỉ lưu trong phiên'),
        firebase ? findsNothing : findsOneWidget,
      );
      expect(find.textContaining('chưa được xác minh bằng GPS'), findsOneWidget);
    });
  }
}
