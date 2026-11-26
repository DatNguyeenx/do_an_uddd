import 'package:do_an/data/places_data.dart';
import 'package:do_an/models/review.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/utils/text_utils.dart';
import 'package:flutter_test/flutter_test.dart';

Place _place(
  String id, {
  String name = 'Địa danh',
  String location = 'Quảng Ninh',
  String category = 'Biển',
  double rating = 0,
  int reviewCount = 0,
  bool hidden = false,
}) =>
    Place(
      id: id,
      name: name,
      location: location,
      category: category,
      rating: rating,
      reviewCount: reviewCount,
      description: '',
      imageUrl: '',
      isHidden: hidden,
    );

void main() {
  group('normalizeVietnamese', () {
    test('bỏ dấu và chuyển chữ thường', () {
      expect(normalizeVietnamese('Vịnh Hạ Long'), 'vinh ha long');
      expect(normalizeVietnamese('ĐÀ LẠT'), 'da lat');
    });
  });

  group('PlaceProvider với dữ liệu mẫu', () {
    test('34 tỉnh/thành, mỗi tỉnh/thành có địa danh, dữ liệu đầy đủ', () {
      final provider = PlaceProvider();
      final provinces = provider.provinces.map((p) => p.name).toSet();
      final categories = provider.categories.map((c) => c.name).toSet();
      expect(provinces, hasLength(34));
      expect(provinces, isNot(contains('Quảng Nam')), reason: 'đã sáp nhập');
      expect(categories, containsAll(['Biển đảo', 'Núi rừng', 'Tâm linh']));
      expect(provider.places.map((p) => p.id).toSet(),
          hasLength(provider.places.length), reason: 'id không trùng');
      for (final name in provinces) {
        expect(provider.placeCountInProvince(name), greaterThan(0),
            reason: '$name chưa có địa danh');
      }
      for (final p in provider.places) {
        expect(provinces, contains(p.location), reason: p.name);
        expect(categories, contains(p.category), reason: p.name);
        expect(p.hasCoordinates, isTrue, reason: p.name);
        expect(p.lat, inInclusiveRange(8, 23.5), reason: p.name);
        expect(p.lng, inInclusiveRange(102, 110), reason: p.name);
        expect(p.description.length, greaterThan(60), reason: p.name);
        expect(p.address, isNot(p.location), reason: p.name);
      }
    });

    test('mọi địa danh mẫu có ảnh trên Cloudinary, không trùng nhau', () {
      final urls = samplePlaces.map((p) => p.imageUrl).toList();
      for (final p in samplePlaces) {
        expect(
          p.imageUrl,
          startsWith('https://res.cloudinary.com/tyy9tokx/image/upload/'
              'f_auto,q_auto,c_limit,w_1600/'),
          reason: p.name,
        );
      }
      expect(urls.toSet(), hasLength(urls.length));
    });

    test('tìm không dấu theo tên hoặc tỉnh', () {
      final provider = PlaceProvider();
      expect(provider.search(query: 'ha long').single.name, 'Vịnh Hạ Long');
      expect(
        provider.search(query: 'hoi an').single.location,
        'Đà Nẵng',
        reason: 'Hội An thuộc Đà Nẵng từ 01/7/2025',
      );
      expect(provider.search(query: 'ninh binh'), hasLength(4));
    });

    test('lọc kết hợp tỉnh/thành và loại hình', () {
      final provider = PlaceProvider();
      expect(provider.search(province: 'Ninh Bình'), hasLength(4));
      expect(
        provider.search(province: 'Ninh Bình', category: 'Tâm linh'),
        hasLength(2),
      );
      expect(
        provider.search(province: 'Ninh Bình', category: 'Biển đảo'),
        isEmpty,
      );
    });
  });

  group('Ẩn địa danh', () {
    test('địa danh ẩn không hiện với người dùng và yêu thích', () {
      final provider = PlaceProvider(places: [_place('a'), _place('b')], reviews: []);
      provider.toggleFavorite('a');
      provider.setPlaceHidden('a', true);
      expect(provider.visiblePlaces.map((p) => p.id), ['b']);
      expect(provider.search(), hasLength(1));
      expect(provider.favoritePlaces, isEmpty);
      expect(provider.places, hasLength(2), reason: 'admin vẫn thấy');
    });
  });

  group('Đánh giá', () {
    test('điểm trung bình gộp điểm mẫu và đánh giá đang hiển thị', () {
      final provider = PlaceProvider(
        places: [_place('a', rating: 4.0, reviewCount: 3)],
        reviews: [],
      );
      final place = provider.byId('a')!;
      expect(provider.ratingOf(place), 4.0);

      final review = provider.addReview(
        placeId: 'a',
        author: 'Tôi',
        stars: 5,
        content: 'Rất đẹp, đáng để quay lại',
      );
      // (4*3 + 5) / 4 = 4.25 → 4.3 (làm tròn 1 chữ số)
      expect(provider.ratingOf(place), 4.3);
      expect(provider.reviewCountOf(place), 4);

      provider.setReviewHidden(review.id, true);
      expect(provider.ratingOf(place), 4.0);
      expect(provider.reviewsFor('a'), isEmpty);

      provider.setReviewHidden(review.id, false);
      provider.removeReview(review.id);
      expect(provider.reviewCountOf(place), 3);
    });

    test('địa danh chưa có đánh giá có điểm 0', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      expect(provider.ratingOf(provider.byId('a')!), 0);
    });

    test('từ chối số sao ngoài khoảng 1–5', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      expect(
        () => provider.addReview(placeId: 'a', author: 'x', stars: 6, content: 'abc'),
        throwsArgumentError,
      );
    });

    test('xoá địa danh xoá luôn đánh giá và yêu thích', () {
      final provider = PlaceProvider(
        places: [_place('a')],
        reviews: [
          Review(
            id: 'r1',
            placeId: 'a',
            author: 'x',
            stars: 4,
            content: 'ok',
            createdAt: DateTime(2026),
          ),
        ],
      );
      provider.toggleFavorite('a');
      provider.removePlace('a');
      expect(provider.reviews, isEmpty);
      expect(provider.isFavorite('a'), isFalse);
    });

    test('mỗi người chỉ đánh giá một địa danh một lần', () {
      final provider = PlaceProvider(
        places: [_place('a'), _place('b')],
        reviews: [],
      );
      final first = provider.addReview(
        placeId: 'a',
        author: 'Tôi',
        authorId: 'me',
        stars: 4,
        content: 'Lần đầu ghé thăm',
      );
      expect(
        () => provider.addReview(
          placeId: 'a',
          author: 'Tôi',
          authorId: 'me',
          stars: 5,
          content: 'Đánh giá lần hai',
        ),
        throwsStateError,
      );

      // Địa danh khác và người khác vẫn đánh giá được.
      provider.addReview(
          placeId: 'b', author: 'Tôi', authorId: 'me', stars: 3, content: 'Ổn');
      provider.addReview(
          placeId: 'a', author: 'Bạn', authorId: 'other', stars: 5, content: 'Đẹp');

      // Đánh giá bị admin ẩn vẫn tính là đã đánh giá.
      provider.setReviewHidden(first.id, true);
      expect(provider.reviewBy(placeId: 'a', authorId: 'me'), isNotNull);

      // Xoá đánh giá của mình thì được viết lại.
      provider.removeReview(first.id);
      expect(provider.reviewBy(placeId: 'a', authorId: 'me'), isNull);
      provider.addReview(
          placeId: 'a', author: 'Tôi', authorId: 'me', stars: 5, content: 'Viết lại');
    });

    test('sửa đánh giá giữ ngày gửi và tính lại điểm', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      final review = provider.addReview(
        placeId: 'a',
        author: 'Tôi',
        authorId: 'me',
        stars: 2,
        content: 'Chưa ưng lắm',
      );
      provider.updateReview(review.id, stars: 5, content: '  Đi lần hai thấy rất đẹp  ');
      final updated = provider.reviewBy(placeId: 'a', authorId: 'me')!;
      expect(updated.stars, 5);
      expect(updated.content, 'Đi lần hai thấy rất đẹp');
      expect(updated.createdAt, review.createdAt);
      expect(provider.ratingOf(provider.byId('a')!), 5.0);
    });

    test('đổi tên tác giả theo authorId', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      provider.addReview(
        placeId: 'a',
        author: 'Tên cũ',
        authorId: 'me',
        stars: 4,
        content: 'Nội dung đánh giá',
      );
      provider.renameReviewAuthor('me', 'Tên mới');
      expect(provider.reviews.single.author, 'Tên mới');
    });
  });

  group('Ảnh đánh giá', () {
    test('toMap/fromMap giữ ảnh, dữ liệu cũ không có ảnh vẫn đọc được', () {
      final review = Review(
        id: '1_u',
        placeId: '1',
        author: 'Lan',
        authorId: 'u',
        stars: 4,
        content: 'Đẹp',
        createdAt: DateTime(2026, 11, 1),
        photos: const ['https://a/1.jpg', 'https://a/2.jpg'],
      );
      final map = review.toMap();
      expect(map['photos'], ['https://a/1.jpg', 'https://a/2.jpg']);
      final back = Review.fromMap({...map, 'id': '1_u'});
      expect(back.photos, review.photos);

      final legacy = Review.fromMap({
        'id': 'x',
        'placeId': '1',
        'author': 'Cũ',
        'stars': 5,
        'content': 'Không có ảnh',
      });
      expect(legacy.photos, isEmpty);
      expect(
        Review.fromMap({'id': 'y', 'photos': ['https://a/1.jpg', 3, '']}).photos,
        ['https://a/1.jpg'],
      );
    });

    test('thêm, sửa ảnh và gom ảnh từ đánh giá đang hiển thị', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      final lan = provider.addReview(
        placeId: 'a',
        author: 'Lan',
        authorId: 'lan',
        stars: 5,
        content: 'Rất đẹp, nên đi',
        photos: const ['https://a/1.jpg'],
      );
      final binh = provider.addReview(
        placeId: 'a',
        author: 'Bình',
        authorId: 'binh',
        stars: 4,
        content: 'Đông nhưng vui',
        photos: const ['https://b/1.jpg', 'https://b/2.jpg'],
      );
      expect(provider.visitorPhotosOf('a'), hasLength(3));

      provider.updateReview(lan.id, stars: 4, content: 'Vẫn đẹp lắm');
      expect(provider.reviewBy(placeId: 'a', authorId: 'lan')!.photos,
          ['https://a/1.jpg']);
      provider.updateReview(lan.id,
          stars: 4, content: 'Vẫn đẹp lắm', photos: const []);
      expect(provider.reviewBy(placeId: 'a', authorId: 'lan')!.photos, isEmpty);

      provider.setReviewHidden(binh.id, true);
      expect(provider.visitorPhotosOf('a'), isEmpty);
      provider.setReviewHidden(binh.id, false);
      expect(provider.visitorPhotosOf('a'), ['https://b/1.jpg', 'https://b/2.jpg']);
    });

    test('không cho quá 3 ảnh', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      const four = ['1', '2', '3', '4'];
      expect(
        () => provider.addReview(
          placeId: 'a',
          author: 'Lan',
          stars: 5,
          content: 'Rất đẹp, nên đi',
          photos: four,
        ),
        throwsArgumentError,
      );
      final r = provider.addReview(
        placeId: 'a',
        author: 'Lan',
        stars: 5,
        content: 'Rất đẹp, nên đi',
      );
      expect(
        () => provider.updateReview(r.id, stars: 5, content: 'x', photos: four),
        throwsArgumentError,
      );
    });
  });

  group('Tỉnh/thành và loại hình', () {
    test('đổi tên tỉnh cập nhật địa danh liên quan', () {
      final provider = PlaceProvider(places: [_place('a', location: 'Cũ')], reviews: []);
      final id = provider.provinces.single.id;
      provider.saveProvince(id: id, name: 'Mới');
      expect(provider.byId('a')!.location, 'Mới');
      expect(provider.placeCountInProvince('Mới'), 1);
    });

    test('không xoá tỉnh/loại hình còn địa danh', () {
      final provider = PlaceProvider(places: [_place('a')], reviews: []);
      expect(provider.removeProvince(provider.provinces.single.id), isFalse);
      expect(provider.removeCategory(provider.categories.single.id), isFalse);
      provider.removePlace('a');
      expect(provider.removeProvince(provider.provinces.single.id), isTrue);
      expect(provider.provinces, isEmpty);
    });
  });

  test('clearSession xoá yêu thích', () {
    final provider = PlaceProvider(places: [_place('a')], reviews: []);
    provider.toggleFavorite('a');
    provider.clearSession();
    expect(provider.isFavorite('a'), isFalse);
  });
}
