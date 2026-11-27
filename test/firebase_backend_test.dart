import 'package:do_an/data/places_data.dart';
import 'package:do_an/models/post.dart';
import 'package:do_an/provider/account_provider.dart';
import 'package:do_an/provider/admin_provider.dart';
import 'package:do_an/provider/checkin_provider.dart';
import 'package:do_an/provider/comment_provider.dart';
import 'package:do_an/provider/firebase_account_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/provider/profile_provider.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:do_an/services/seed_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

/// Chờ các stream Firestore giả phát dữ liệu.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late FakeFirebaseFirestore db;
  late RemoteStore store;

  setUp(() {
    db = FakeFirebaseFirestore();
    store = FirestoreStore(db);
  });

  group('SeedService', () {
    test('nạp dữ liệu mẫu và PlaceProvider đọc lại theo thời gian thực',
        () async {
      final places = PlaceProvider(store: store);
      addTearDown(places.dispose);
      await settle();
      expect(places.isLoaded, isTrue);
      expect(places.places, isEmpty);

      await SeedService.seed(store);
      await settle();

      expect(places.places, hasLength(samplePlaces.length));
      expect(places.places.first.name, 'Vịnh Hạ Long',
          reason: 'giữ đúng thứ tự dữ liệu mẫu');
      expect(places.provinces, hasLength(34));
      expect(places.provinces.first.name, 'Hà Nội');
      expect(places.categories.map((c) => c.name),
          containsAll(['Biển đảo', 'Núi rừng', 'Văn hóa']));
      expect(places.reviews, hasLength(12));
      expect(places.search(query: 'ha long').single.lat, isNotNull);
    });

    test('cập nhật từ bản mẫu cũ: dọn tỉnh/thành cũ, giữ dữ liệu admin',
        () async {
      // Trạng thái Firestore do bản mẫu cũ tạo ra.
      await db.collection('provinces').doc('province0').set({'name': 'Quảng Nam'});
      await db.collection('provinces').doc('province1').set({'name': 'Kon Tum'});
      await db.collection('categories').doc('category0').set({'name': 'Biển'});
      await db.collection('destinations').doc('3').set({
        'name': 'Phố cổ Hội An',
        'location': 'Quảng Nam',
        'isHidden': true,
      });
      // Địa danh admin tự thêm vẫn dùng tỉnh cũ "Kon Tum".
      await db.collection('destinations').doc('admin-1').set({
        'name': 'Ngục Kon Tum',
        'location': 'Kon Tum',
        'category': 'Di tích lịch sử',
      });

      final places = PlaceProvider(store: store);
      final admin = AdminProvider(
        places: places,
        posts: PostProvider(),
        store: store,
      );
      addTearDown(admin.dispose);
      addTearDown(places.dispose);
      await settle();
      expect(admin.canSeed, isTrue);
      expect(admin.isFirstSeed, isFalse);

      await admin.seedSampleData();
      await settle();

      final provinceIds =
          (await db.collection('provinces').get()).docs.map((d) => d.id);
      expect(provinceIds, isNot(contains('province0')));
      expect(provinceIds, contains('province1'), reason: 'còn địa danh dùng');
      expect(provinceIds, contains('da-nang'));
      expect(
        (await db.collection('categories').get()).docs.map((d) => d.id),
        isNot(contains('category0')),
      );
      final hoiAn = places.byId('3')!;
      expect(hoiAn.location, 'Đà Nẵng');
      expect(hoiAn.isHidden, isTrue, reason: 'giữ trạng thái admin đã ẩn');
      expect(places.byId('admin-1'), isNotNull);
      expect(admin.canSeed, isFalse, reason: 'đã đủ dữ liệu mẫu');
    });

    test('địa danh mẫu đã nạp nhưng thiếu ảnh được bổ sung khi cập nhật',
        () async {
      await SeedService.seed(store);
      await db.collection('destinations').doc('20').update({'imageUrl': ''});

      final places = PlaceProvider(store: store);
      final admin = AdminProvider(
        places: places,
        posts: PostProvider(),
        store: store,
      );
      addTearDown(admin.dispose);
      addTearDown(places.dispose);
      await settle();
      expect(admin.missingSeedCount, 1);
      expect(admin.isFirstSeed, isFalse);

      await admin.seedSampleData();
      await settle();
      expect(places.byId('20')!.imageUrl, isNotEmpty);
      expect(admin.canSeed, isFalse);
    });

    test('nạp lại không xoá dữ liệu cũ (merge)', () async {
      await db.collection('posts').doc('1').set({'likedBy': ['u1'], 'likeCount': 5});
      await SeedService.seed(store);
      final doc = await db.collection('posts').doc('1').get();
      expect(doc.data()!['likedBy'], ['u1']);
      expect(doc.data()!['title'], isNotEmpty);
    });
  });

  group('PlaceProvider với Firestore', () {
    test('đánh giá có id {placeId}_{uid}, sửa và ẩn được ghi xuống', () async {
      await SeedService.seed(store);
      final places = PlaceProvider(store: store);
      addTearDown(places.dispose);
      await settle();

      places.addReview(
        placeId: '1',
        author: 'Lan',
        authorId: 'uid-lan',
        stars: 5,
        content: 'Rất đẹp và sạch sẽ',
      );
      await settle();
      final saved = await db.collection('reviews').doc('1_uid-lan').get();
      expect(saved.data()!['stars'], 5);

      places.updateReview('1_uid-lan', stars: 3, content: 'Đông khách');
      places.setReviewHidden('1_uid-lan', true);
      await settle();
      final updated = await db.collection('reviews').doc('1_uid-lan').get();
      expect(updated.data()!['stars'], 3);
      expect(updated.data()!['isHidden'], isTrue);
      expect(places.reviewsFor('1').any((r) => r.id == '1_uid-lan'), isFalse);
    });

    test('ảnh đánh giá được ghi và đọc lại, đánh giá cũ không có ảnh',
        () async {
      await db.collection('reviews').doc('1_cu').set({
        'placeId': '1',
        'author': 'Cũ',
        'authorId': 'cu',
        'stars': 4,
        'content': 'Đánh giá trước khi có ảnh',
        'isHidden': false,
      });
      final places = PlaceProvider(store: store);
      addTearDown(places.dispose);
      await settle();
      expect(places.reviewBy(placeId: '1', authorId: 'cu')!.photos, isEmpty);

      places.addReview(
        placeId: '1',
        author: 'Lan',
        authorId: 'uid-lan',
        stars: 5,
        content: 'Rất đẹp và sạch sẽ',
        photos: const ['https://a/1.jpg', 'https://a/2.jpg'],
      );
      await settle();
      var saved = await db.collection('reviews').doc('1_uid-lan').get();
      expect(saved.data()!['photos'], ['https://a/1.jpg', 'https://a/2.jpg']);
      expect(places.visitorPhotosOf('1'), hasLength(2));

      places.updateReview('1_uid-lan',
          stars: 5, content: 'Rất đẹp và sạch sẽ', photos: const ['https://a/2.jpg']);
      await settle();
      saved = await db.collection('reviews').doc('1_uid-lan').get();
      expect(saved.data()!['photos'], ['https://a/2.jpg']);

      places.updateReview('1_uid-lan', stars: 4, content: 'Chỉ đổi sao');
      await settle();
      saved = await db.collection('reviews').doc('1_uid-lan').get();
      expect(saved.data()!['photos'], ['https://a/2.jpg']);

      places.setReviewHidden('1_uid-lan', true);
      await settle();
      expect(places.visitorPhotosOf('1'), isEmpty);
    });

    test('yêu thích lưu ở users/{uid}.favorites', () async {
      await SeedService.seed(store);
      await db.collection('users').doc('u1').set({'name': 'Lan'});
      final places = PlaceProvider(store: store);
      addTearDown(places.dispose);
      places.bindUser('u1');
      await settle();

      places.toggleFavorite('2');
      await settle();
      final user = await db.collection('users').doc('u1').get();
      expect(user.data()!['favorites'], ['2']);

      // Đăng nhập lại (provider mới) vẫn thấy yêu thích cũ.
      final again = PlaceProvider(store: store);
      addTearDown(again.dispose);
      again.bindUser('u1');
      await settle();
      expect(again.favoritePlaces.single.id, '2');
    });

    test('đổi tên tỉnh cập nhật địa danh trên Firestore', () async {
      await SeedService.seed(store);
      final places = PlaceProvider(store: store);
      addTearDown(places.dispose);
      await settle();
      final ninhBinh = places.provinces.firstWhere((p) => p.name == 'Ninh Bình');
      places.saveProvince(id: ninhBinh.id, name: 'Tỉnh Ninh Bình');
      await settle();
      final doc = await db.collection('destinations').doc('13').get();
      expect(doc.data()!['location'], 'Tỉnh Ninh Bình');
    });
  });

  group('PostProvider và CommentProvider với Firestore', () {
    test('lượt thích theo từng người dùng', () async {
      await SeedService.seed(store);
      final posts = PostProvider(store: store);
      addTearDown(posts.dispose);
      await settle();
      expect(posts.articles.any((p) => p.id == '4'), isFalse,
          reason: 'bài nháp không hiện');

      posts.bindUser('u1');
      final before = posts.byId('1')!.likeCount;
      posts.toggleLike('1');
      await settle();
      expect(posts.byId('1')!.isLiked, isTrue);
      expect(posts.byId('1')!.likeCount, before + 1);

      posts.bindUser('u2');
      expect(posts.byId('1')!.isLiked, isFalse, reason: 'người khác chưa thích');
    });

    test('đếm bài đã thích, đã lưu và giữ nguyên khi mở lại app', () async {
      await SeedService.seed(store);
      final posts = PostProvider(store: store);
      addTearDown(posts.dispose);
      await settle();
      posts.bindUser('u1');
      final community = posts.addCommunityPost(
        author: 'Bình',
        authorId: 'u2',
        title: 'Hỏi đường',
        content: 'Đi Sa Pa thế nào?',
        category: 'Hỏi đáp',
      );
      await settle();

      for (final id in ['1', community.id]) {
        posts.toggleLike(id);
        posts.toggleBookmark(id);
      }
      expect((posts.likedCount, posts.bookmarkedCount), (2, 2));
      await settle();
      expect((posts.likedCount, posts.bookmarkedCount), (2, 2),
          reason: 'dữ liệu Firestore gửi về không ghi đè');
      expect(posts.lastError, isNull);

      final reopened = PostProvider(store: store);
      addTearDown(reopened.dispose);
      await settle();
      expect(reopened.likedCount, 0, reason: 'chưa gắn người dùng');
      reopened.bindUser('u1');
      expect((reopened.likedCount, reopened.bookmarkedCount), (2, 2));

      reopened.setStatus(community.id, PostStatus.hidden);
      expect((reopened.likedCount, reopened.bookmarkedCount), (1, 1),
          reason: 'bài bị ẩn không tính');
    });

    test('bài cộng đồng và bình luận được lưu, xoá kèm bình luận', () async {
      final posts = PostProvider(store: store);
      final comments = CommentProvider(store: store);
      addTearDown(posts.dispose);
      addTearDown(comments.dispose);
      comments.setCurrentAuthor('Lan', authorId: 'u1');

      final post = posts.addCommunityPost(
        author: 'Lan',
        authorId: 'u1',
        title: 'Hỏi đường',
        content: 'Đi Sa Pa thế nào?',
        category: 'Hỏi đáp',
      );
      comments.addComment(postId: post.id, content: 'Đi xe khách nhé');
      await settle();
      expect(posts.communityPosts.single.title, 'Hỏi đường');
      expect(comments.getCommentCount(post.id), 1);
      expect(comments.getCommentsByPostId(post.id).single.authorId, 'u1');

      posts.setStatus(post.id, PostStatus.hidden);
      await settle();
      expect(posts.communityPosts, isEmpty);

      comments.removeCommentsForPost(post.id);
      posts.removePost(post.id);
      await settle();
      expect((await db.collection('comments').get()).docs, isEmpty);
      expect((await db.collection('posts').get()).docs, isEmpty);
    });
  });

  test('check-in lưu ở users/{uid}/checkins', () async {
    await SeedService.seed(store);
    final places = PlaceProvider(store: store);
    final checkIns = CheckInProvider(store: store);
    addTearDown(places.dispose);
    addTearDown(checkIns.dispose);
    await settle();

    checkIns.bindUser('u1');
    checkIns.add(places.byId('1')!, 'Đẹp quá');
    await settle();
    final docs = await db.collection('users/u1/checkins').get();
    expect(docs.docs.single.data()['placeName'], 'Vịnh Hạ Long');
    expect(checkIns.entries.single.note, 'Đẹp quá');
  });

  group('FirebaseAccountProvider', () {
    test('đăng ký tạo hồ sơ users/{uid} với vai trò thành viên', () async {
      final auth = MockFirebaseAuth();
      final accounts = FirebaseAccountProvider(auth: auth, store: store);
      addTearDown(accounts.dispose);
      await accounts.ready;

      final result = await accounts.register(
        name: 'Lan Anh',
        email: 'lan@vietdi.vn',
        password: 'matkhau1',
      );
      expect(result, RegisterResult.success);
      final uid = auth.currentUser!.uid;
      final doc = await db.collection('users').doc(uid).get();
      expect(doc.data()!['role'], 'user');
      expect(doc.data()!['status'], 'active');
      expect(accounts.current!.name, 'Lan Anh');
      expect(accounts.isAdmin, isFalse);
      expect(accounts.canChangeEmail, isFalse);
    });

    test('ảnh đại diện lưu vào users/{uid} và nạp lại vào hồ sơ', () async {
      final auth = MockFirebaseAuth();
      final accounts = FirebaseAccountProvider(auth: auth, store: store);
      addTearDown(accounts.dispose);
      await accounts.ready;
      await accounts.register(
        name: 'Lan Anh',
        email: 'lan@vietdi.vn',
        password: 'matkhau1',
      );
      final uid = auth.currentUser!.uid;
      const url = 'https://res.cloudinary.com/demo/image/upload/a.jpg';

      expect(
        await accounts.updateInfo(uid,
            name: 'Lan Anh', email: 'lan@vietdi.vn', phone: '', avatarUrl: url),
        isTrue,
      );
      final doc = await db.collection('users').doc(uid).get();
      expect(doc.data()!['avatarUrl'], url);

      final profile = ProfileProvider()..loadAccount(accounts.current);
      expect(profile.avatarUrl, url);
    });

    test('đăng nhập: tài khoản bị khoá bị đăng xuất, admin nhận đúng vai trò',
        () async {
      final user = MockUser(uid: 'u-locked', email: 'khoa@vietdi.vn');
      final auth = MockFirebaseAuth(mockUser: user);
      await db.collection('users').doc('u-locked').set({
        'name': 'Khoá',
        'email': 'khoa@vietdi.vn',
        'role': 'user',
        'status': 'locked',
      });
      final accounts = FirebaseAccountProvider(auth: auth, store: store);
      addTearDown(accounts.dispose);
      await accounts.ready;

      expect(await accounts.signIn('khoa@vietdi.vn', 'x'), SignInResult.locked);
      expect(accounts.isGuest, isTrue);

      await db.collection('users').doc('u-locked').update({
        'status': 'active',
        'role': 'admin',
      });
      expect(await accounts.signIn('khoa@vietdi.vn', 'x'), SignInResult.success);
      expect(accounts.isAdmin, isTrue);
      await settle();
      expect(accounts.accounts.map((a) => a.id), contains('u-locked'),
          reason: 'admin tải được danh sách tài khoản');
    });

    test('tài khoản khoá: Rules chặn đọc sau khi bị đăng xuất vẫn báo đã khoá',
        () async {
      final user = MockUser(uid: 'u-locked', email: 'khoa@vietdi.vn');
      final auth = MockFirebaseAuth(mockUser: user);
      await db.collection('users').doc('u-locked').set({
        'name': 'Khoá',
        'email': 'khoa@vietdi.vn',
        'role': 'user',
        'status': 'locked',
      });
      final accounts = FirebaseAccountProvider(
        auth: auth,
        store: _SlowRulesStore(db, auth),
      );
      addTearDown(accounts.dispose);
      await accounts.ready;

      expect(await accounts.signIn('khoa@vietdi.vn', 'x'), SignInResult.locked);
      expect(auth.currentUser, isNull);
    });

    test('sai mật khẩu và email đã dùng trả về lỗi tương ứng', () async {
      final auth = MockFirebaseAuth();
      whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
          .on(auth)
          .thenThrow(FirebaseAuthException(code: 'invalid-credential'));
      whenCalling(Invocation.method(#createUserWithEmailAndPassword, null))
          .on(auth)
          .thenThrow(FirebaseAuthException(code: 'email-already-in-use'));
      final accounts = FirebaseAccountProvider(auth: auth, store: store);
      addTearDown(accounts.dispose);
      await accounts.ready;

      expect(await accounts.signIn('a@vietdi.vn', 'sai'),
          SignInResult.wrongCredentials);
      expect(
        await accounts.register(name: 'A', email: 'a@vietdi.vn', password: '123456'),
        RegisterResult.emailInUse,
      );
    });

    test('admin khoá tài khoản thành viên, không khoá được admin', () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'admin1', email: 'admin@vietdi.vn'),
      );
      await db.collection('users').doc('admin1').set({
        'name': 'Admin',
        'email': 'admin@vietdi.vn',
        'role': 'admin',
        'status': 'active',
      });
      await db.collection('users').doc('m1').set({
        'name': 'Thành viên',
        'email': 'm1@vietdi.vn',
        'role': 'user',
        'status': 'active',
      });
      final accounts = FirebaseAccountProvider(auth: auth, store: store);
      addTearDown(accounts.dispose);
      await accounts.ready;
      await accounts.signIn('admin@vietdi.vn', 'x');
      await settle();

      await accounts.setLocked('m1', true);
      await accounts.setLocked('admin1', true);
      expect((await db.collection('users').doc('m1').get()).data()!['status'],
          'locked');
      expect(
          (await db.collection('users').doc('admin1').get()).data()!['status'],
          'active');
    });
  });
}

/// Giống máy thật: đọc hồ sơ chậm hơn bộ nghe, và Rules từ chối khi đã bị
/// đăng xuất.
class _SlowRulesStore extends FirestoreStore {
  _SlowRulesStore(super.db, this.auth);

  final FirebaseAuth auth;

  @override
  Future<Map<String, dynamic>?> getDoc(String path, String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    if (auth.currentUser == null) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
    }
    return super.getDoc(path, id);
  }
}
