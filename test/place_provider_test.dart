import 'package:do_an/models/place.dart';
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
    test('tạo tỉnh/thành và loại hình từ địa danh', () {
      final provider = PlaceProvider();
      expect(provider.places, hasLength(15));
      expect(provider.provinces.map((p) => p.name), contains('Ninh Bình'));
      expect(
        provider.categories.map((c) => c.name),
        containsAll(['Biển', 'Núi', 'Văn hóa']),
      );
      expect(provider.places.every((p) => p.hasCoordinates), isTrue);
    });

    test('tìm không dấu theo tên hoặc tỉnh', () {
      final provider = PlaceProvider();
      expect(provider.search(query: 'ha long').single.name, 'Vịnh Hạ Long');
      expect(provider.search(query: 'ninh binh'), hasLength(2));
    });

    test('lọc kết hợp tỉnh/thành và loại hình', () {
      final provider = PlaceProvider();
      expect(provider.search(province: 'Ninh Bình'), hasLength(2));
      expect(
        provider.search(province: 'Ninh Bình', category: 'Biển'),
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
