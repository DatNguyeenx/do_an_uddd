import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/places_data.dart';
import '../data/sample_reviews.dart';
import '../data/taxonomy_data.dart';
import '../models/app_notification.dart';
import '../services/remote_store.dart';
import '../services/write_errors.dart';
import '../utils/text_utils.dart';
import 'notification_provider.dart';

/// Nguồn dữ liệu chung cho địa danh, tỉnh/thành, loại hình, đánh giá và danh
/// sách yêu thích. Cả màn hình người dùng lẫn trang quản trị
/// (qua `AdminProvider`) đều đọc/ghi tại đây nên thay đổi hiển thị ngay ở
/// hai phía.
///
/// Có [RemoteStore] (Firestore) thì dữ liệu được tải theo thời gian thực và
/// mọi thay đổi được ghi xuống; không có thì dùng dữ liệu mẫu trong bộ nhớ.
class PlaceProvider extends ChangeNotifier {
  PlaceProvider({
    List<Place>? places,
    List<Review>? reviews,
    this._store,
    this._notifications,
  })
      : _places = _store == null ? List.of(places ?? samplePlaces) : [],
        _reviews = _store == null ? List.of(reviews ?? sampleReviews) : [] {
    if (_store == null && places == null) {
      _provinces = List.of(sampleProvinces);
      _categories = List.of(sampleCategories);
      _resolveTaxonomyIds();
      _loaded = true;
    } else if (_store == null) {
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
      _resolveTaxonomyIds();
      _loaded = true;
    } else {
      _listen();
    }
  }

  static const placesPath = 'destinations';
  static const provincesPath = 'provinces';
  static const categoriesPath = 'categories';
  static const reviewsPath = 'reviews';
  static const usersPath = 'users';

  final RemoteStore? _store;
  final NotificationProvider? _notifications;
  final List<Place> _places;
  final List<Review> _reviews;
  List<Province> _provinces = [];
  List<PlaceCategory> _categories = [];
  final Set<String> _favoriteIds = {};
  final List<StreamSubscription<dynamic>> _subs = [];
  StreamSubscription<Map<String, dynamic>?>? _userSub;
  String? _uid;
  bool _loaded = false;
  int _idSeed = 0;

  /// `false` khi đang chờ dữ liệu Firestore lần đầu.
  bool get isLoaded => _loaded;
  bool get usesRemote => _store != null;

  static List<String> _distinct(Iterable<String> values) =>
      values.toSet().toList();

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idSeed++}';

  /// Sắp xếp tài liệu theo `createdAt` (cũ → mới, hoặc ngược lại).
  static List<Map<String, dynamic>> _sorted(
    List<Map<String, dynamic>> docs, {
    bool newestFirst = false,
  }) {
    int key(Map<String, dynamic> m) =>
        readDate(m['createdAt'])?.millisecondsSinceEpoch ?? 0;
    return List.of(docs)
      ..sort((a, b) => newestFirst ? key(b) - key(a) : key(a) - key(b));
  }

  void _listen() {
    final store = _store!;
    _subs.addAll([
      store.watchCollection(placesPath).listen((docs) {
        _places
          ..clear()
          ..addAll(_sorted(docs, newestFirst: true).map(Place.fromMap));
        _resolveTaxonomyIds();
        _loaded = true;
        notifyListeners();
      }, onError: _onError),
      store.watchCollection(provincesPath).listen((docs) {
        _provinces = _sorted(docs).map(Province.fromMap).toList();
        _resolveTaxonomyIds();
        notifyListeners();
      }, onError: _onError),
      store.watchCollection(categoriesPath).listen((docs) {
        _categories = _sorted(docs).map(PlaceCategory.fromMap).toList();
        _resolveTaxonomyIds();
        notifyListeners();
      }, onError: _onError),
      store.watchCollection(reviewsPath).listen((docs) {
        _reviews
          ..clear()
          ..addAll(docs.map(Review.fromMap));
        notifyListeners();
      }, onError: _onError),
    ]);
  }

  /// Dữ liệu cũ chỉ lưu tên tỉnh/loại hình: gắn id theo tên trong bộ nhớ
  /// (không ghi xuống, việc đó do công cụ chuyển dữ liệu làm). Id đã có thì
  /// giữ nguyên.
  void _resolveTaxonomyIds() {
    for (var i = 0; i < _places.length; i++) {
      final p = _places[i];
      if (p.provinceId != null && p.categoryId != null) continue;
      _places[i] = p.withTaxonomyIds(
        p.provinceId ?? provinceIdByName(_provinces, p.location),
        p.categoryId ?? categoryIdByName(_categories, p.category),
      );
    }
  }

  /// So id nếu cả hai bên đều có id, không thì so tên.
  static bool _belongs(
    String? placeTaxId,
    String placeTaxName,
    String? id,
    String name,
  ) =>
      placeTaxId != null && id != null
          ? placeTaxId == id
          : normalizeTaxonomyName(placeTaxName) == normalizeTaxonomyName(name);

  bool _inProvince(Place p, String name) => _belongs(
        p.provinceId,
        p.location,
        provinceIdByName(_provinces, name),
        name,
      );

  bool _inCategory(Place p, String name) => _belongs(
        p.categoryId,
        p.category,
        categoryIdByName(_categories, name),
        name,
      );

  /// Lỗi đồng bộ gần nhất (vd: mất mạng, bị Security Rules từ chối).
  Object? lastError;

  void _onError(Object error) {
    lastError = error;
    _loaded = true;
    debugPrint('PlaceProvider: $error');
    notifyListeners();
  }

  void _write(Future<void> Function(RemoteStore store) action) {
    final store = _store;
    if (store == null) return;
    action(store).catchError((Object e) {
      _onError(e);
      WriteErrors.report(e);
    });
  }

  /// Gắn dữ liệu riêng (yêu thích) của người dùng [uid]; `null` là khách.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _userSub?.cancel();
    _userSub = null;
    _favoriteIds.clear();
    final store = _store;
    if (store != null && uid != null) {
      _userSub = store.watchDoc(usersPath, uid).listen((data) {
        _favoriteIds
          ..clear()
          ..addAll(readStringList(data?['favorites']));
        notifyListeners();
      }, onError: _onError);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _userSub?.cancel();
    super.dispose();
  }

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
      final matchesProvince = province == null || _inProvince(p, province);
      final matchesCategory = category == null || _inCategory(p, category);
      return matchesQuery && matchesProvince && matchesCategory;
    }).toList(growable: false);
  }

  /// Thêm mới nếu [input.id] rỗng, ngược lại cập nhật. Trả về địa danh đã lưu.
  ///
  /// Form quản trị nhập tên tỉnh/loại hình nên id được tính lại theo tên.
  Place savePlace(Place input) {
    final now = DateTime.now();
    final place = input.withTaxonomyIds(
      provinceIdByName(_provinces, input.location),
      categoryIdByName(_categories, input.category),
    );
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
              provinceId: place.provinceId,
              categoryId: place.categoryId,
              lat: place.lat,
              lng: place.lng,
              isHidden: place.isHidden,
              sourceUrl: place.sourceUrl,
              imageCredits: place.imageCredits,
              createdAt: now,
              updatedAt: now,
            )
          : place.copyWith(createdAt: now, updatedAt: now);
      _places.insert(0, created);
      _write((s) => s.set(placesPath, created.id, {
            ...created.toMap(),
            'createdAt': now,
            'updatedAt': now,
          }));
      notifyListeners();
      return created;
    }
    final updated = place.copyWith(updatedAt: now);
    _places[index] = updated;
    _write((s) => s.set(
          placesPath,
          updated.id,
          {...updated.toMap(), 'updatedAt': now},
          merge: true,
        ));
    notifyListeners();
    return updated;
  }

  void setPlaceHidden(String id, bool hidden) {
    final index = _places.indexWhere((p) => p.id == id);
    if (index == -1) return;
    _places[index] = _places[index].copyWith(isHidden: hidden);
    _write((s) => s.update(placesPath, id, {'isHidden': hidden}));
    notifyListeners();
  }

  /// Xoá địa danh cùng đánh giá và mục yêu thích liên quan.
  void removePlace(String id) {
    final reviewIds =
        _reviews.where((r) => r.placeId == id).map((r) => r.id).toList();
    _places.removeWhere((p) => p.id == id);
    _reviews.removeWhere((r) => r.placeId == id);
    _favoriteIds.remove(id);
    _write((s) async {
      await s.delete(placesPath, id);
      for (final reviewId in reviewIds) {
        await s.delete(reviewsPath, reviewId);
      }
    });
    notifyListeners();
  }

  List<Province> get provinces => List.unmodifiable(_provinces);
  List<PlaceCategory> get categories => List.unmodifiable(_categories);

  int placeCountInProvince(String name) =>
      _places.where((p) => _inProvince(p, name)).length;
  int placeCountInCategory(String name) =>
      _places.where((p) => _inCategory(p, name)).length;

  /// Cập nhật bản sao tên [field] trên các địa danh thuộc tỉnh/loại hình [id],
  /// kể cả địa danh cũ chưa có id mà còn mang tên [oldName].
  void _renameInPlaces(
    String field,
    String id,
    String oldName,
    String newName,
  ) {
    final changed = <String, Map<String, dynamic>>{};
    for (var i = 0; i < _places.length; i++) {
      final p = _places[i];
      if (field == 'location' &&
          _belongs(p.provinceId, p.location, id, oldName)) {
        _places[i] = p.copyWith(location: newName, provinceId: id);
      } else if (field == 'category' &&
          _belongs(p.categoryId, p.category, id, oldName)) {
        _places[i] = p.copyWith(category: newName, categoryId: id);
      } else {
        continue;
      }
      changed[p.id] = {
        field: newName,
        field == 'location' ? 'provinceId' : 'categoryId': id,
      };
    }
    if (changed.isNotEmpty) {
      _write((s) => s.setMany(placesPath, changed, merge: true));
    }
  }

  void saveProvince({String? id, required String name, String description = ''}) {
    final index = id == null ? -1 : _provinces.indexWhere((p) => p.id == id);
    if (index == -1) {
      final created =
          Province(id: _newId('province'), name: name, description: description);
      _provinces.add(created);
      final now = DateTime.now();
      _write((s) => s.set(provincesPath, created.id, {
            ...created.toMap(),
            'createdAt': now,
            'updatedAt': now,
          }));
    } else {
      final oldName = _provinces[index].name;
      _provinces[index] =
          _provinces[index].copyWith(name: name, description: description);
      final updated = _provinces[index];
      _write((s) => s.set(
            provincesPath,
            updated.id,
            {...updated.toMap(), 'updatedAt': DateTime.now()},
            merge: true,
          ));
      if (oldName != name) {
        _renameInPlaces('location', updated.id, oldName, name);
      }
    }
    notifyListeners();
  }

  /// Trả về `false` nếu còn địa danh thuộc tỉnh/thành này.
  bool removeProvince(String id) {
    final province = _provinces.where((p) => p.id == id).firstOrNull;
    if (province == null) return true;
    if (_places.any(
      (p) => _belongs(p.provinceId, p.location, id, province.name),
    )) {
      return false;
    }
    _provinces.remove(province);
    _write((s) => s.delete(provincesPath, id));
    notifyListeners();
    return true;
  }

  void saveCategory({String? id, required String name, String description = ''}) {
    final index = id == null ? -1 : _categories.indexWhere((c) => c.id == id);
    if (index == -1) {
      final created = PlaceCategory(
        id: _newId('category'),
        name: name,
        description: description,
      );
      _categories.add(created);
      final now = DateTime.now();
      _write((s) => s.set(categoriesPath, created.id, {
            ...created.toMap(),
            'createdAt': now,
            'updatedAt': now,
          }));
    } else {
      final oldName = _categories[index].name;
      _categories[index] =
          _categories[index].copyWith(name: name, description: description);
      final updated = _categories[index];
      _write((s) => s.set(
            categoriesPath,
            updated.id,
            {...updated.toMap(), 'updatedAt': DateTime.now()},
            merge: true,
          ));
      if (oldName != name) {
        _renameInPlaces('category', updated.id, oldName, name);
      }
    }
    notifyListeners();
  }

  /// Trả về `false` nếu còn địa danh thuộc loại hình này.
  bool removeCategory(String id) {
    final category = _categories.where((c) => c.id == id).firstOrNull;
    if (category == null) return true;
    if (_places.any(
      (p) => _belongs(p.categoryId, p.category, id, category.name),
    )) {
      return false;
    }
    _categories.remove(category);
    _write((s) => s.delete(categoriesPath, id));
    notifyListeners();
    return true;
  }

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
  ///
  /// Đánh giá của người dùng có id `{placeId}_{authorId}` để Firestore cũng
  /// đảm bảo mỗi người một đánh giá.
  Review addReview({
    required String placeId,
    required String author,
    required int stars,
    required String content,
    String? authorId,
    List<String> photos = const [],
  }) {
    if (stars < 1 || stars > 5) {
      throw ArgumentError.value(stars, 'stars', 'phải từ 1 đến 5');
    }
    _checkPhotos(photos);
    if (authorId != null &&
        reviewBy(placeId: placeId, authorId: authorId) != null) {
      throw StateError('Mỗi người chỉ được đánh giá một địa danh một lần');
    }
    final review = Review(
      id: authorId == null ? _newId('review') : '${placeId}_$authorId',
      placeId: placeId,
      author: author,
      authorId: authorId,
      stars: stars,
      content: content.trim(),
      createdAt: DateTime.now(),
      photos: List.unmodifiable(photos),
    );
    _reviews.add(review);
    _write((s) => s.set(reviewsPath, review.id, review.toMap()));
    notifyListeners();
    return review;
  }

  /// Sửa số sao, nội dung và ảnh của một đánh giá (giữ nguyên ngày gửi).
  /// [photos] là `null` thì giữ ảnh cũ.
  void updateReview(
    String id, {
    required int stars,
    required String content,
    List<String>? photos,
  }) {
    if (stars < 1 || stars > 5) {
      throw ArgumentError.value(stars, 'stars', 'phải từ 1 đến 5');
    }
    if (photos != null) _checkPhotos(photos);
    final index = _reviews.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final now = DateTime.now();
    _reviews[index] = _reviews[index].copyWith(
      stars: stars,
      content: content.trim(),
      photos: photos == null ? null : List.unmodifiable(photos),
      updatedAt: now,
    );
    _write((s) => s.update(reviewsPath, id, {
          'stars': stars,
          'content': content.trim(),
          'photos': ?photos,
          'updatedAt': now,
        }));
    notifyListeners();
  }

  static void _checkPhotos(List<String> photos) {
    if (photos.length > Review.maxPhotos) {
      throw ArgumentError.value(
        photos.length,
        'photos',
        'tối đa ${Review.maxPhotos} ảnh',
      );
    }
  }

  /// Ảnh từ các đánh giá đang hiển thị của địa danh, đánh giá mới nhất trước.
  List<String> visitorPhotosOf(String placeId) => [
        for (final review in reviewsFor(placeId)) ...review.photos,
      ];

  void setReviewHidden(String id, bool hidden) {
    final index = _reviews.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final before = _reviews[index];
    _reviews[index] = before.copyWith(isHidden: hidden);
    if (hidden && !before.isHidden) {
      _notifications?.notify(
        recipientId: before.authorId,
        type: NotificationType.contentHidden,
        targetType: NotificationTarget.place,
        targetId: before.placeId,
        sourceId: before.id,
        message: before.content,
      );
    }
    _write((s) => s.update(reviewsPath, id, {'isHidden': hidden}));
    notifyListeners();
  }

  void removeReview(String id) {
    _reviews.removeWhere((r) => r.id == id);
    _write((s) => s.delete(reviewsPath, id));
    notifyListeners();
  }

  /// Đổi tên tác giả trên các đánh giá của [authorId] (khi sửa hồ sơ).
  void renameReviewAuthor(String authorId, String newName) {
    final changed = <String, Map<String, dynamic>>{};
    for (var i = 0; i < _reviews.length; i++) {
      if (_reviews[i].authorId == authorId && _reviews[i].author != newName) {
        _reviews[i] = _reviews[i].copyWith(author: newName);
        changed[_reviews[i].id] = {'author': newName};
      }
    }
    if (changed.isEmpty) return;
    _write((s) => s.setMany(reviewsPath, changed, merge: true));
    notifyListeners();
  }

  bool isFavorite(String placeId) => _favoriteIds.contains(placeId);

  void toggleFavorite(String placeId) {
    final added = !_favoriteIds.remove(placeId);
    if (added) _favoriteIds.add(placeId);
    final uid = _uid;
    if (uid != null) {
      _write((s) => added
          ? s.addToArray(usersPath, uid, 'favorites', placeId)
          : s.removeFromArray(usersPath, uid, 'favorites', placeId));
    }
    notifyListeners();
  }

  /// Địa danh yêu thích đang hiển thị, theo thứ tự danh sách địa danh.
  List<Place> get favoritePlaces => visiblePlaces
      .where((p) => _favoriteIds.contains(p.id))
      .toList(growable: false);

  /// Xoá dữ liệu gắn với phiên đăng nhập khỏi máy (gọi khi đăng xuất).
  void clearSession() {
    if (_favoriteIds.isEmpty) return;
    _favoriteIds.clear();
    notifyListeners();
  }
}
