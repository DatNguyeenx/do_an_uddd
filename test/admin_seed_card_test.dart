import 'package:do_an/provider/account_provider.dart';
import 'package:do_an/provider/admin_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/screens/admin_dashboard.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Firestore còn trống: tổng quan hiện thẻ nạp dữ liệu mẫu. Trên điện thoại
/// (khổ ~400 điểm) thẻ này từng làm cả trang trắng.
Future<void> _pumpDashboard(WidgetTester tester, {double width = 400}) async {
  tester.view.physicalSize = Size(width * 2.5, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  final store = FirestoreStore(FakeFirebaseFirestore());
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<RemoteStore?>.value(value: null),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => PlaceProvider(store: store)),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(
          create: (context) => AdminProvider(
            places: context.read<PlaceProvider>(),
            posts: context.read<PostProvider>(),
            accounts: context.read<AccountProvider>(),
            store: store,
          ),
        ),
      ],
      child: const MaterialApp(home: AdminDashboard()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('thẻ nạp dữ liệu mẫu hiện đúng trên điện thoại', (tester) async {
    await _pumpDashboard(tester);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('chưa có địa danh'), findsOneWidget);
    expect(find.text('Nạp dữ liệu mẫu'), findsOneWidget);
    expect(find.text('Địa danh'), findsWidgets, reason: 'thẻ số liệu bên dưới');
  });

  testWidgets('thẻ nạp dữ liệu mẫu không lỗi khi cỡ chữ x2', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpDashboard(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Nạp dữ liệu mẫu'), findsOneWidget);
  });

  testWidgets('máy tính bảng vẫn hiện thẻ theo hàng ngang', (tester) async {
    await _pumpDashboard(tester, width: 1000);
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
  });
}
