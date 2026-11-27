import 'package:do_an/models/account.dart';
import 'package:do_an/models/comment.dart';
import 'package:do_an/models/place.dart';
import 'package:do_an/models/post.dart';
import 'package:do_an/models/review.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:do_an/services/seed_service.dart';
import 'package:do_an/utils/text_utils.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  group('Đọc dữ liệu cũ', () {
    test('bài viết: date chuỗi, nhãn trạng thái tiếng Việt, likeCount lệch', () {
      final post = Post.fromMap({
        'id': 'p1',
        'title': 'Bài cũ',
        'date': '05/09/2026',
        'status': 'Bản nháp',
        'likeCount': 124,
        'likedBy': ['a', 'b'],
      });
      expect(post.createdAt, DateTime(2026, 9, 5));
      expect(post.updatedAt, post.createdAt);
      expect(post.createdLabel, '05/09/2026');
      expect(post.status, PostStatus.draft);
      expect(post.likeCount, 2, reason: 'likeCount luôn theo likedBy');
    });

    test('bài viết v2 và giá trị lạ', () {
      final at = DateTime(2026, 10, 1, 8);
      final post = Post.fromMap({
        'id': 'p2',
        'createdAt': at,
        'updatedAt': at.add(const Duration(days: 2)),
        'status': 'hidden',
        'likeCount': 3,
      });
      expect(post.updatedLabel, '03/10/2026');
      expect(post.status, PostStatus.hidden);
      expect(post.likeCount, 3, reason: 'chưa có likedBy thì đọc likeCount');
      expect(PostStatus.parse('???'), PostStatus.published);
      expect(PostStatus.parse('Đã ẩn'), PostStatus.hidden);
      expect(post.toMap().containsKey('date'), isFalse);
      expect(post.toMap()['status'], 'hidden');
    });

    test('bình luận: date cũ dd/MM/yyyy, "Vừa xong" không suy ra được ngày', () {
      final old = Comment.fromMap({'id': 'c1', 'date': '10/09/2026'});
      expect(old.createdAt, DateTime(2026, 9, 10));
      expect(old.timeLabel(now: DateTime(2026, 11, 26)), '10/09/2026');

      final vague = Comment.fromMap({
        'id': 'c2',
        'date': 'Vừa xong',
        'likedBy': ['u1'],
        'likeCount': 9,
      });
      expect(vague.createdAt, isNull);
      expect(vague.timeLabel(), '');
      expect(vague.likeCount, 1);
      expect(vague.toMap().containsKey('date'), isFalse);
    });

    test('ngày tương đối của bình luận', () {
      final now = DateTime(2026, 11, 26, 12);
      expect(relativeTime(now, now: now), 'Vừa xong');
      expect(relativeTime(now.subtract(const Duration(minutes: 5)), now: now),
          '5 phút trước');
      expect(relativeTime(now.subtract(const Duration(hours: 2)), now: now),
          '2 giờ trước');
      expect(relativeTime(now.subtract(const Duration(days: 3)), now: now),
          '3 ngày trước');
      expect(relativeTime(DateTime(2026, 9, 1), now: now), '01/09/2026');
      expect(parseVietnameseDate('31/02/2026'), isNull);
    });

    test('địa danh cũ chỉ có tên tỉnh/loại hình', () {
      final place = Place.fromMap({
        'id': 'x',
        'name': 'Cũ',
        'location': 'Đà Nẵng',
        'category': 'Văn hóa',
      });
      expect(place.provinceId, isNull);
      expect(place.categoryId, isNull);
      expect(place.imageCredits, isEmpty);
      expect(place.sourceUrl, isNull);
    });

    test('địa danh v2 có ghi nguồn ảnh', () {
      final place = Place.fromMap({
        'id': 'y',
        'name': 'Mới',
        'provinceId': 'da-nang',
        'categoryId': 'van-hoa',
        'imageUrl': 'https://img/a.jpg',
        'sourceUrl': 'https://vi.wikipedia.org/wiki/A',
        'imageCredits': [
          {
            'url': 'https://img/a.jpg',
            'author': 'Tác giả',
            'license': 'CC BY-SA 4.0',
            'sourceUrl': 'https://commons.wikimedia.org/wiki/File:A.jpg',
          },
          {'author': 'thiếu url nên bỏ'},
        ],
      });
      expect(place.imageCredits, hasLength(1));
      expect(place.imageCredit!.license, 'CC BY-SA 4.0');
      final map = place.toMap();
      expect(map['provinceId'], 'da-nang');
      expect((map['imageCredits'] as List).single['author'], 'Tác giả');
      expect(Place.fromMap({...map, 'id': 'y'}).imageCredits,
          place.imageCredits);
    });

    test('tài khoản: nhãn cũ, member, createdAt thay joinedAt', () {
      expect(Account.fromMap({'id': 'a', 'role': 'member'}).role,
          AccountRole.user);
      expect(Account.fromMap({'id': 'a', 'role': 'Admin'}).role,
          AccountRole.admin);
      expect(Account.fromMap({'id': 'a', 'status': 'Đã khoá'}).isLocked, isTrue);
      final created = DateTime(2026, 1, 1);
      expect(Account.fromMap({'id': 'a', 'createdAt': created}).joinedAt,
          created);
      final account = Account.fromMap({'id': 'a', 'role': 'admin'});
      expect(account.toMap()['role'], 'admin');
      expect(Account.fromMap({'id': 'b'}).toMap()['role'], 'user');
    });

    test('đánh giá cũ không có updatedAt', () {
      final at = DateTime(2026, 9, 1);
      final review = Review.fromMap({'id': 'r', 'stars': 4, 'createdAt': at});
      expect(review.updatedAt, at);
      expect(review.toMap()['updatedAt'], at);
    });
  });

  group('PlaceProvider gắn id tỉnh/loại hình', () {
    late FakeFirebaseFirestore db;
    late RemoteStore store;

    setUp(() {
      db = FakeFirebaseFirestore();
      store = FirestoreStore(db);
    });

    test('địa danh cũ được gắn id theo tên, lọc và đếm vẫn đúng', () async {
      await db.collection('provinces').doc('da-nang').set({'name': 'Đà Nẵng'});
      await db.collection('categories').doc('van-hoa').set({'name': 'Văn hóa'});
      await db.collection('destinations').doc('old').set({
        'name': 'Hội An',
        'location': ' đà  nẵng ',
        'category': 'Văn hóa',
      });
      final places = PlaceProvider(store: store);
      addTearDown(places.dispose);
      await settle();

      final old = places.byId('old')!;
      expect(old.provinceId, 'da-nang');
      expect(old.categoryId, 'van-hoa');
      expect(places.search(province: 'Đà Nẵng'), hasLength(1));
      expect(places.placeCountInCategory('Văn hóa'), 1);
      final doc = await db.collection('destinations').doc('old').get();
      expect(doc.data()!.containsKey('provinceId'), isFalse,
          reason: 'chỉ gắn trong bộ nhớ, công cụ chuyển dữ liệu mới ghi');
    });

    test('đổi tên tỉnh cập nhật bản sao tên, lưu địa danh ghi id', () async {
      final places = PlaceProvider();
      final province = places.provinces.firstWhere((p) => p.name == 'Đà Nẵng');
      final before = places.placeCountInProvince('Đà Nẵng');
      expect(before, greaterThan(0));

      places.saveProvince(id: province.id, name: 'TP Đà Nẵng');
      expect(places.placeCountInProvince('TP Đà Nẵng'), before);
      expect(
        places.places.where((p) => p.provinceId == province.id).map((p) => p.location).toSet(),
        {'TP Đà Nẵng'},
      );
      expect(places.removeProvince(province.id), isFalse);

      final saved = places.savePlace(places.places.first.copyWith(location: 'TP Đà Nẵng'));
      expect(saved.provinceId, province.id);
      expect(saved.updatedAt, isNotNull);
    });
  });

  group('SeedService giữ lượt thích thật', () {
    late FakeFirebaseFirestore db;
    late RemoteStore store;

    setUp(() {
      db = FakeFirebaseFirestore();
      store = FirestoreStore(db);
    });

    test('nạp lần đầu: bài, bình luận mẫu 0 lượt thích; địa danh có id', () async {
      await SeedService.seed(store);
      final post = (await db.collection('posts').doc('1').get()).data()!;
      expect(post['likeCount'], 0);
      expect(post['likedBy'], isEmpty);
      expect(post['bookmarkedBy'], isEmpty);
      expect(post['status'], 'published');
      expect(post.containsKey('date'), isFalse);
      expect(post['createdAt'], isNotNull);

      final comment = (await db.collection('comments').doc('c1').get()).data()!;
      expect(comment['likeCount'], 0);
      expect(comment['likedBy'], isEmpty);

      final place = (await db.collection('destinations').doc('1').get()).data()!;
      expect(place['provinceId'], isNotNull);
      expect(place['categoryId'], isNotNull);
      expect(place['updatedAt'], isNotNull);
    });

    test('cập nhật dữ liệu không ghi đè likeCount, likedBy, trạng thái', () async {
      await SeedService.seed(store);
      await db.collection('posts').doc('1').update({
        'likedBy': ['u1', 'u2'],
        'likeCount': 2,
        'bookmarkedBy': ['u1'],
        'status': 'hidden',
      });
      await db.collection('comments').doc('c1').update({
        'likedBy': ['u3'],
        'likeCount': 1,
      });
      final reviewId = (await db.collection('reviews').get())
          .docs
          .firstWhere((d) => d.data()['isHidden'] == false)
          .id;
      await db.collection('reviews').doc(reviewId).update({'isHidden': true});

      await SeedService.seed(store);

      final post = (await db.collection('posts').doc('1').get()).data()!;
      expect(post['likedBy'], ['u1', 'u2']);
      expect(post['likeCount'], 2);
      expect(post['bookmarkedBy'], ['u1']);
      expect(post['status'], 'hidden');
      final comment = (await db.collection('comments').doc('c1').get()).data()!;
      expect(comment['likeCount'], 1);
      expect(comment['likedBy'], ['u3']);
      final review = await db.collection('reviews').doc(reviewId).get();
      expect(review.data()!['isHidden'], isTrue);

      final posts = PostProvider(store: store);
      addTearDown(posts.dispose);
      await settle();
      expect(posts.byId('1')!.likeCount, 2);
    });
  });
}
