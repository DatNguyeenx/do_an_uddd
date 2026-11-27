import 'package:do_an/data/places_data.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:do_an/widgets/write_error_listener.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

FirebaseException _denied() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

Future<void> _pumpApp(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => WriteErrorListener(child: child!),
        home: const Scaffold(body: SizedBox()),
      ),
    );

Future<void> _waitSnack(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  late FakeFirebaseFirestore db;
  late RemoteStore store;

  setUp(() {
    db = FakeFirebaseFirestore();
    store = FirestoreStore(db);
  });

  testWidgets('sửa đánh giá bị máy chủ từ chối thì báo cho người dùng', (
    tester,
  ) async {
    await _pumpApp(tester);
    final places = PlaceProvider(store: store);
    addTearDown(places.dispose);
    final review = places.addReview(
      placeId: samplePlaces.first.id,
      author: 'Lan',
      authorId: 'u1',
      stars: 4,
      content: 'Đẹp',
    );
    await _waitSnack(tester);
    expect(find.byType(SnackBar), findsNothing);

    whenCalling(Invocation.method(#update, null))
        .on(db.collection(PlaceProvider.reviewsPath).doc(review.id))
        .thenThrow(_denied());
    places.updateReview(review.id, stars: 2, content: 'Tạm được');
    await _waitSnack(tester);

    expect(
      find.text('Máy chủ từ chối thao tác này, thay đổi chưa được lưu.'),
      findsOneWidget,
    );
    expect(places.lastError, isA<FirebaseException>());
  });

  testWidgets('xoá bài viết bị từ chối cũng báo lỗi', (tester) async {
    await _pumpApp(tester);
    await db.collection('posts').doc('p1').set({
      'title': 'Sa Pa',
      'isCommunity': true,
      'authorId': 'u1',
    });
    final posts = PostProvider(store: store);
    addTearDown(posts.dispose);
    await _waitSnack(tester);
    expect(posts.posts, hasLength(1));

    whenCalling(Invocation.method(#delete, null))
        .on(db.collection('posts').doc('p1'))
        .thenThrow(_denied());
    posts.removePost('p1');
    await _waitSnack(tester);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
