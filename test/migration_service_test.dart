import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:do_an/screens/admin/widgets/migration_card.dart';
import 'package:do_an/services/migration_service.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:do_an/services/seed_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 11, 26, 9);

/// Firestore giả mang dữ liệu kiểu cũ (trước lược đồ v2).
Future<FakeFirebaseFirestore> legacyDb() async {
  final db = FakeFirebaseFirestore();
  await db.collection('provinces').doc('da-nang').set({'name': 'Đà Nẵng'});
  await db.collection('categories').doc('van-hoa').set({
    'name': 'Văn hóa',
    'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
  });
  await db.collection('destinations').doc('hoi-an').set({
    'name': 'Hội An',
    'location': 'Đà Nẵng',
    'category': 'Văn hóa',
  });
  await db.collection('destinations').doc('la').set({
    'name': 'Lạ',
    'location': 'Tỉnh không có',
    'category': 'Văn hóa',
  });
  await db.collection('reviews').doc('r1').set({
    'placeId': 'hoi-an',
    'stars': 5,
    'createdAt': Timestamp.fromDate(DateTime(2026, 9, 2)),
  });
  await db.collection('posts').doc('p1').set({
    'title': 'Bài cũ',
    'date': '05/09/2026',
    'status': 'Đã xuất bản',
    'likeCount': 124,
    'likedBy': ['u1'],
  });
  await db.collection('posts').doc('p2').set({
    'title': 'Bài nháp',
    'date': 'không rõ',
    'status': 'Bản nháp',
    'likeCount': 0,
  });
  await db.collection('comments').doc('c1').set({
    'postId': 'p1',
    'content': 'Bình luận cũ',
    'date': '2 giờ trước',
    'likeCount': 3,
  });
  await db.collection('comments').doc('c2').set({
    'postId': 'p1',
    'content': 'Có ngày',
    'date': '06/09/2026',
    'likeCount': 0,
    'likedBy': <String>[],
  });
  return db;
}

void main() {
  group('MigrationService', () {
    test('xem trước: đếm đúng thay đổi, chưa ghi gì', () async {
      final db = await legacyDb();
      final service = MigrationService(FirestoreStore(db), clock: () => _now);
      final plan = await service.scan();

      expect(plan.countByPath, {
        'provinces': 1,
        'categories': 1,
        'destinations': 2,
        'reviews': 1,
        'posts': 2,
        'comments': 2,
      });
      final posts = plan.countByReason['posts']!;
      expect(posts['đổi status sang mã'], 2);
      expect(posts['sửa likeCount'], 1);
      expect(posts['xoá date'], 2);
      expect(plan.warnings.single, contains('Tỉnh không có'));

      final p1 = await db.collection('posts').doc('p1').get();
      expect(p1.data()!['date'], '05/09/2026', reason: 'xem trước không ghi');
    });

    test('sao lưu JSON chứa bản gốc, ngày dạng ISO', () async {
      final db = await legacyDb();
      final plan =
          await MigrationService(FirestoreStore(db), clock: () => _now).scan();
      final backup =
          jsonDecode(plan.backupJson(at: _now)) as Map<String, dynamic>;
      expect(backup['createdAt'], _now.toIso8601String());
      final docs = backup['documents'] as Map<String, dynamic>;
      expect(docs['posts']['p1']['likeCount'], 124);
      expect(docs['posts']['p1']['date'], '05/09/2026');
      expect(docs['categories']['van-hoa']['createdAt'],
          DateTime(2026, 1, 1).toIso8601String());
      expect(docs['posts']['p1'].containsKey('id'), isFalse);
    });

    test('ghi đúng lược đồ v2, chạy lại không còn gì để đổi', () async {
      final db = await legacyDb();
      final service = MigrationService(FirestoreStore(db), clock: () => _now);
      await service.apply(await service.scan());

      final p1 = (await db.collection('posts').doc('p1').get()).data()!;
      expect(p1.containsKey('date'), isFalse);
      expect(p1['status'], 'published');
      expect(p1['likeCount'], 1);
      expect(p1['bookmarkedBy'], isEmpty);
      expect((p1['createdAt'] as Timestamp).toDate(), DateTime(2026, 9, 5));
      expect((p1['updatedAt'] as Timestamp).toDate(), DateTime(2026, 9, 5));

      final p2 = (await db.collection('posts').doc('p2').get()).data()!;
      expect(p2['status'], 'draft');
      expect(p2['likedBy'], isEmpty);
      expect((p2['createdAt'] as Timestamp).toDate(), _now,
          reason: 'date không đọc được thì lấy thời điểm chạy');

      final c1 = (await db.collection('comments').doc('c1').get()).data()!;
      expect(c1['likeCount'], 0);
      expect(c1['likedBy'], isEmpty);
      expect((c1['createdAt'] as Timestamp).toDate(), DateTime(2026, 9, 5),
          reason: 'không có ngày thì lấy ngày của bài viết');
      final c2 = (await db.collection('comments').doc('c2').get()).data()!;
      expect((c2['createdAt'] as Timestamp).toDate(), DateTime(2026, 9, 6));

      final hoiAn =
          (await db.collection('destinations').doc('hoi-an').get()).data()!;
      expect(hoiAn['provinceId'], 'da-nang');
      expect(hoiAn['categoryId'], 'van-hoa');
      expect(hoiAn['imageCredits'], isEmpty);
      expect(hoiAn['location'], 'Đà Nẵng', reason: 'giữ bản sao tên');
      final la = (await db.collection('destinations').doc('la').get()).data()!;
      expect(la.containsKey('provinceId'), isFalse);
      expect(la['categoryId'], 'van-hoa');

      final r1 = (await db.collection('reviews').doc('r1').get()).data()!;
      expect((r1['updatedAt'] as Timestamp).toDate(), DateTime(2026, 9, 2));

      final again = await service.scan();
      expect(again.isEmpty, isTrue);
      expect(again.warnings, hasLength(1), reason: 'tỉnh lạ vẫn cần xem tay');
      final countBefore = (await db.collection('posts').get()).size;
      await service.apply(again);
      expect((await db.collection('posts').get()).size, countBefore);
    });

    test('dữ liệu do seed mới tạo đã đúng v2', () async {
      final db = FakeFirebaseFirestore();
      final store = FirestoreStore(db);
      await SeedService.seed(store);
      final plan = await MigrationService(store, clock: () => _now).scan();
      expect(plan.isEmpty, isTrue, reason: '${plan.countByReason}');
      expect(plan.warnings, isEmpty);
    });

    test('tài liệu bị xoá giữa lúc quét và ghi thì báo lỗi, không tạo lại',
        () async {
      final db = await legacyDb();
      final service = MigrationService(FirestoreStore(db), clock: () => _now);
      final plan = await service.scan();
      await db.collection('reviews').doc('r1').delete();
      await expectLater(service.apply(plan), throwsA(anything));
      expect((await db.collection('reviews').doc('r1').get()).exists, isFalse);
    });
  });

  group('MigrationCard', () {
    testWidgets('quét, phải sao lưu mới ghi được, ghi xong quét lại ra 0',
        (tester) async {
      // Màn hình cao để SnackBar sao lưu không che nút Ghi.
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = await legacyDb();
      String? exported;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MigrationCard(
              store: FirestoreStore(db),
              exportBackup: (name, json) async {
                exported = json;
                return true;
              },
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Quét dữ liệu'));
      await tester.runAsync(() => Future<void>.delayed(
            const Duration(milliseconds: 50),
          ));
      await tester.pumpAndSettle();
      expect(find.text('9 tài liệu sẽ đổi:'), findsOneWidget);
      expect(find.textContaining('Tỉnh không có'), findsOneWidget);

      final write = find.widgetWithText(FilledButton, 'Ghi (cần sao lưu trước)');
      expect(tester.widget<FilledButton>(write).onPressed, isNull);

      await tester.ensureVisible(find.text('Sao lưu JSON'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sao lưu JSON'));
      await tester.pumpAndSettle();
      expect(exported, contains('"p1"'));

      await tester.ensureVisible(find.text('Ghi thay đổi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ghi thay đổi'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Ghi'));
      await tester.runAsync(() => Future<void>.delayed(
            const Duration(milliseconds: 50),
          ));
      await tester.pumpAndSettle();
      expect(find.text('Đã chuyển 9 tài liệu.'), findsOneWidget);
      expect(
        (await db.collection('posts').doc('p1').get()).data()!['status'],
        'published',
      );

      await tester.ensureVisible(find.text('Quét lại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quét lại'));
      await tester.runAsync(() => Future<void>.delayed(
            const Duration(milliseconds: 50),
          ));
      await tester.pumpAndSettle();
      expect(
        find.text('Dữ liệu đã theo lược đồ v2, không có gì cần đổi.'),
        findsOneWidget,
      );
    });

    testWidgets('bản demo (không có Firestore) thì ẩn thẻ', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MigrationCard()));
      expect(find.text('Chuyển dữ liệu sang lược đồ v2'), findsNothing);
    });
  });
}
