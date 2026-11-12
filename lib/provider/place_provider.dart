import 'package:flutter/foundation.dart';

import '../data/places_data.dart';
import '../data/sample_reviews.dart';
import '../models/taxonomy.dart';
import '../utils/text_utils.dart';

/// Nguồn dữ liệu chung cho địa danh, tỉnh/thành, loại hình, đánh giá và danh
/// sách yêu thích. Cả màn hình người dùng lẫn trang quản trị
/// (qua `AdminProvider`) đều đọc/ghi tại đây nên thay đổi hiển thị ngay ở
/// hai phía. Dữ liệu vẫn chỉ nằm trong bộ nhớ (chưa nối Firebase).
class PlaceProvider extends ChangeNotifier {
  PlaceProvider({List<Place>? places, List<Review>? reviews})
      : _places = List.of(places ?? samplePlaces),
        _reviews = List.of(reviews ?? sampleReviews) {
    _provinces = _distinct(_places.map((p) => p.location))
        .indexed
        .map((e) => Province(
              id: 'province${e.$1}',
              name: e.$2,
              description: 'Điểm đến tại ${e.$2}',
            ))
        .toList();
    _categories = _distinct(_places.map((p) => p.category))
        .indexed
        .map((e) => PlaceCategory(
              id: 'category${e.$1}',
              name: e.$2,
              description: 'Các điểm du lịch ${e.$2.toLowerCase()} nổi bật',
            ))
        .toList();
  }

  final List<Place> _places;
  final List<Review> _reviews;
  late final List<Province> _provinces;
  late final List<PlaceCategory> _categories;
  final Set<String> _favoriteIds = {};
  int _idSeed = 0;

  static List<String> _distinct(Iterable<String> values) =>
      values.toSet().toList();

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idSeed++}';

  // ---------------------------------------------------------------------------
  // Địa danh
  // ---------------------------------------------------------------------------

  /// Tất cả địa danh, kể cả địa danh bị ẩn (dùng cho admin).
  List<Place> get places => List.unmodifiable(_places);

  /// Địa danh người dùng được thấy.
  List<Place> get visiblePlaces =>
      _places.where((p) => !p.isHidden).toList(growable: false);

  Place? byId(String id) {
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  /// Lọc địa danh hiển thị theo từ khoá (không dấu, khớp tên hoặc tỉnh),
  /// tỉnh/thành và loại hình. `null` nghĩa là không lọc theo tiêu chí đó.
  List<Place> search({String query = '', String? province, String? category}) {
    final q = normalizeVietnamese(query.trim());
    return visiblePlaces.where((p) {
      final matchesQuery = q.isEmpty ||
          normalizeVietnamese(p.name).contains(q) ||
          normalizeVietnamese(p.location).contains(q);
      final matchesProvince = province == null || p.location == province;
      final matchesCategory = category == null || p.category == category;
      return matchesQuery && matchesProvince && matchesCategory;
    }).toList(growable: false);
  }

  /// Thêm mới nếu [place.id] rỗng, ngược lại cập nhật. Trả về địa danh đã lưu.
  Place savePlace(Place place) {
    final index = _places.indexWhere((p) => p.id == place.id);
    if (index == -1) {
      final created = place.id.isEmpty
          ? Place(
              id: _newId('place'),
              name: place.name,
              location: place.location,
              category: place.category,
              rating: 0,
              reviewCount: 0,
              description: place.description,
              imageUrl: place.imageUrl,
              address: place.address,
              lat: place.lat,
              lng: place.lng,
              isHidden: place.isHidden,
            )
          : place;
      _places.insert(0, created);
      notifyListeners();
      return created;
    }
    _places[index] = place;
    notifyListeners();
    return place;
  }

  void setPlaceHidden(String id, bool hidden) {
    final index = _places.indexWhere((p) => p.id == id);
    if (index == -1) return;
    _places[index] = _places[index].copyWith(isHidden: hidden);
    notifyListeners();
  }

  /// Xoá địa danh cùng đánh giá và mục yêu thích liên quan.
  void removePlace(String id) {
    _places.removeWhere((p) => p.id == id);
    _reviews.removeWhere((r) => r.placeId == id);
    _favoriteIds.remove(id);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Tỉnh/thành và loại hình
  // ---------------------------------------------------------------------------

  List<Province> get provinces => List.unmodifiable(_provinces);
  List<PlaceCategory> get categories => List.unmodifiable(_categories);

  int placeCountInProvince(String name) =>
      _places.where((p) => p.location == name).length;
  int placeCountInCategory(String name) =>
      _places.where((p) => p.category == name).length;

  void saveProvince({String? id, required String name, String description = ''}) {
    final index = id == null ? -1 : _provinces.indexWhere((p) => p.id == id);
    if (index == -1) {
      _provinces.add(
        Province(id: _newId('province'), name: name, description: description),
      );
    } else {
      final oldName = _provinces[index].name;
      _provinces[index] =
          _provinces[index].copyWith(name: name, description: description);
      if (oldName != name) {
        for (var i = 0; i < _places.length; i++) {
          if (_places[i].location == oldName) {
            _places[i] = _places[i].copyWith(location: name);
          }
        }
      }
    }
    notifyListeners();
  }

  /// Trả về `false` nếu còn địa danh thuộc tỉnh/thành này.
  bool removeProvince(String id) {
    final province = _provinces.where((p) => p.id == id).firstOrNull;
    if (province == null) return true;
    if (placeCountInProvince(province.name) > 0) return false;
    _provinces.remove(province);
    notifyListeners();
    return true;
  }

  void saveCategory({String? id, required String name, String description = ''}) {
    final index = id == null ? -1 : _categories.indexWhere((c) => c.id == id);
    if (index == -1) {
      _categories.add(
        PlaceCategory(id: _newId('category'), name: name, description: description),
      );
    } else {
      final oldName = _categories[index].name;
      _categories[index] =
          _categories[index].copyWith(name: name, description: description);
      if (oldName != name) {
        for (var i = 0; i < _places.length; i++) {
          if (_places[i].category == oldName) {
            _places[i] = _places[i].copyWith(category: name);
          }
        }
      }
    }
    notifyListeners();
  }

  /// Trả về `false` nếu còn địa danh thuộc loại hình này.
  bool removeCategory(String id) {
    final category = _categories.where((c) => c.id == id).firstOrNull;
    if (category == null) return true;
    if (placeCountInCategory(category.name) > 0) return false;
    _categories.remove(category);
    notifyListeners();
    return true;
  }

  // ---------------------------------------------------------------------------
  // Đánh giá
  // ---------------------------------------------------------------------------

  /// Tất cả đánh giá, kể cả đánh giá bị ẩn (dùng cho admin), mới nhất trước.
  List<Review> get reviews {
    final list = List.of(_reviews)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(list);
  }

  /// Đánh giá đang hiển thị của một địa danh, mới nhất trước.
  List<Review> reviewsFor(String placeId) => reviews
      .where((r) => r.placeId == placeId && !r.isHidden)
      .toList(growable: false);

  /// Số lượt đánh giá = lượt có sẵn trong dữ liệu mẫu + đánh giá đang hiển thị.
  int reviewCountOf(Place place) =>
      place.reviewCount + reviewsFor(place.id).length;

  /// Điểm trung bình có trọng số giữa điểm mẫu và đánh giá đang hiển thị,
  /// làm tròn 1 chữ số thập phân. Trả về 0 nếu chưa có đánh giá nào.
  double ratingOf(Place place) {
    final visible = reviewsFor(place.id);
    final count = place.reviewCount + visible.length;
    if (count == 0) return 0;
    final total = place.rating * place.reviewCount +
        visible.fold<int>(0, (sum, r) => sum + r.stars);
    return double.parse((total / count).toStringAsFixed(1));
  }

  /// Đánh giá của [authorId] cho địa danh, kể cả khi đã bị admin ẩn.
  /// Mỗi người chỉ có tối đa một đánh giá cho mỗi địa danh.
  Review? reviewBy({required String placeId, required String authorId}) {
    for (final review in _reviews) {
      if (review.placeId == placeId && review.authorId == authorId) {
        return review;
      }
    }
    return null;
  }

  /// Thêm đánh giá mới. Ném [StateError] nếu [authorId] đã đánh giá địa danh
  /// này (dùng [updateReview] để sửa).
  Review addReview({
    required String placeId,
    required String author,
    required int stars,
    required String content,
    String? authorId,
  }) {
    if (stars < 1 || stars > 5) {
      throw ArgumentError.value(stars, 'stars', 'phải từ 1 đến 5');
    }
    if (authorId != null &&
        reviewBy(placeId: placeId, authorId: authorId) != null) {
      throw StateError('Mỗi người chỉ được đánh giá một địa danh một lần');
    }
    final review = Review(
      id: _newId('review'),
      placeId: placeId,
      author: author,
      authorId: authorId,
      stars: stars,
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    _reviews.add(review);
    notifyListeners();
    return review;
  }

  /// Sửa số sao và nội dung của một đánh giá (giữ nguyên ngày gửi).
  void updateReview(String id, {required int stars, required String content}) {
    if (stars < 1 || stars > 5) {
      throw ArgumentError.value(stars, 'stars', 'phải từ 1 đến 5');
    }
    final index = _reviews.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _reviews[index] =
        _reviews[index].copyWith(stars: stars, content: content.trim());
    notifyListeners();
  }

  void setReviewHidden(String id, bool hidden) {
    final index = _reviews.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _reviews[index] = _reviews[index].copyWith(isHidden: hidden);
    notifyListeners();
  }

  void removeReview(String id) {
    _reviews.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  /// Đổi tên tác giả trên các đánh giá của [authorId] (khi sửa hồ sơ).
  void renameReviewAuthor(String authorId, String newName) {
    var changed = false;
    for (var i = 0; i < _reviews.length; i++) {
      if (_reviews[i].authorId == authorId && _reviews[i].author != newName) {
        _reviews[i] = _reviews[i].copyWith(author: newName);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Yêu thích (theo phiên đăng nhập)
  // ---------------------------------------------------------------------------

  bool isFavorite(String placeId) => _favoriteIds.contains(placeId);

  void toggleFavorite(String placeId) {
    if (!_favoriteIds.remove(placeId)) _favoriteIds.add(placeId);
    notifyListeners();
  }

  /// Địa danh yêu thích đang hiển thị, theo thứ tự danh sách địa danh.
  List<Place> get favoritePlaces => visiblePlaces
      .where((p) => _favoriteIds.contains(p.id))
      .toList(growable: false);

  /// Xoá dữ liệu gắn với phiên đăng nhập (gọi khi đăng xuất).
  void clearSession() {
    if (_favoriteIds.isEmpty) return;
    _favoriteIds.clear();
    notifyListeners();
  }
}
