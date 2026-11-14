import 'package:flutter/foundation.dart';

import '../models/place.dart';
import '../models/post.dart';
import '../services/remote_store.dart';
import '../services/seed_service.dart';
import '../utils/text_utils.dart';
import 'account_provider.dart';
import 'comment_provider.dart';
import 'place_provider.dart';
import 'post_provider.dart';

/// Một dòng trong bảng quản trị. [values] dùng tên cột tiếng Việt làm khoá
/// ('Tên', 'Tỉnh/thành', 'Trạng thái'...).
class AdminRecord {
  AdminRecord(this.id, this.values, {this.section = ''});

  final String id;
  final String section;
  final Map<String, String> values;

  String get title =>
      values['Tên'] ?? values['Tiêu đề'] ?? values['Người dùng'] ?? '';
  String get subtitle =>
      values['Tỉnh/thành'] ?? values['Email'] ?? values['Địa danh'] ?? '';
  String get status => values['Trạng thái'] ?? 'Đang hiển thị';
}

/// Bộ chuyển đổi giữa giao diện bảng của trang quản trị và dữ liệu thật của
/// app. Mọi thao tác ghi thẳng vào [PlaceProvider] / [PostProvider], nên
/// thêm–sửa–xoá–ẩn trong admin hiện ngay ở phía người dùng.
///
/// Mục "Tài khoản" đọc từ [AccountProvider].
class AdminProvider extends ChangeNotifier {
  AdminProvider({
    required this._places,
    required this._posts,
    this._comments,
    this._store,
    AccountProvider? accounts,
  }) : _accounts = accounts ?? AccountProvider() {
    _places.addListener(notifyListeners);
    _posts.addListener(notifyListeners);
    _comments?.addListener(notifyListeners);
    _accounts.addListener(notifyListeners);
  }

  final PlaceProvider _places;
  final PostProvider _posts;
  final CommentProvider? _comments;
  final AccountProvider _accounts;
  final RemoteStore? _store;
  bool _seeding = false;

  bool get isSeeding => _seeding;

  /// Dùng Firestore và còn thiếu dữ liệu mẫu (chưa nạp lần nào, hoặc bản mẫu
  /// mới có thêm địa danh, tỉnh/thành, loại hình): cho phép nạp/cập nhật.
  bool get canSeed => missingSeedCount > 0;

  /// Firestore chưa có địa danh nào (lần nạp đầu tiên).
  bool get isFirstSeed => canSeed && _places.places.isEmpty;

  int get missingSeedCount {
    if (_store == null || !_places.isLoaded) return 0;
    return SeedService.missingCount(
      placeIds: _places.places.map((p) => p.id),
      provinceIds: _places.provinces.map((p) => p.id),
      categoryIds: _places.categories.map((c) => c.id),
      placesWithoutImage: _places.places
          .where((p) => p.imageUrl.trim().isEmpty)
          .map((p) => p.id),
    );
  }

  /// Nạp dữ liệu mẫu lên Firestore (chỉ admin; Security Rules kiểm tra).
  Future<void> seedSampleData() async {
    final store = _store;
    if (store == null || _seeding) return;
    _seeding = true;
    notifyListeners();
    try {
      await SeedService.seed(store);
    } finally {
      _seeding = false;
      notifyListeners();
    }
  }

  static const visible = 'Đang hiển thị';
  static const hidden = 'Đã ẩn';
  static const active = 'Hoạt động';
  static const locked = 'Đã khóa';


  @override
  void dispose() {
    _places.removeListener(notifyListeners);
    _posts.removeListener(notifyListeners);
    _comments?.removeListener(notifyListeners);
    _accounts.removeListener(notifyListeners);
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Đọc
  // ---------------------------------------------------------------------------

  List<AdminRecord> of(String section) => switch (section) {
        'Địa danh' => _places.places.map(_placeRecord).toList(),
        'Tỉnh/thành' => _places.provinces
            .map((p) => AdminRecord(
                  p.id,
                  {
                    'Tên': p.name,
                    'Số địa danh': '${_places.placeCountInProvince(p.name)}',
                    'Mô tả': p.description,
                  },
                  section: section,
                ))
            .toList(),
        'Loại hình' => _places.categories
            .map((c) => AdminRecord(
                  c.id,
                  {
                    'Tên': c.name,
                    'Số địa danh': '${_places.placeCountInCategory(c.name)}',
                    'Mô tả': c.description,
                  },
                  section: section,
                ))
            .toList(),
        'Bài viết' => _posts.allArticles.map(_postRecord).toList(),
        'Cộng đồng' => _posts.allCommunityPosts.map(_communityRecord).toList(),
        'Đánh giá' => _places.reviews
            .map((r) => AdminRecord(
                  r.id,
                  {
                    'Người dùng': r.author,
                    'Địa danh': _places.byId(r.placeId)?.name ?? '—',
                    'Điểm': '${r.stars}.0',
                    'Nội dung': r.content,
                    'Ngày gửi': formatDate(r.createdAt),
                    'Trạng thái': r.isHidden ? hidden : visible,
                  },
                  section: section,
                ))
            .toList(),
        'Tài khoản' => _accounts.accounts
            .map((a) => AdminRecord(
                  a.id,
                  {
                    'Người dùng': a.name,
                    'Email': a.email,
                    'Vai trò': a.role.label,
                    'Trạng thái': a.isLocked ? locked : active,
                    'Ngày tham gia': formatDate(a.joinedAt),
                  },
                  section: section,
                ))
            .toList(),
        _ => const [],
      };

  AdminRecord _placeRecord(Place p) => AdminRecord(
        p.id,
        {
          'Tên': p.name,
          'Tỉnh/thành': p.location,
          'Loại hình': p.category,
          'Đánh giá': _places.ratingOf(p).toStringAsFixed(1),
          'Địa chỉ': p.address,
          'Mô tả': p.description,
          'Ảnh': p.imageUrl,
          'Trạng thái': p.isHidden ? hidden : visible,
          'Vĩ độ': p.lat?.toString() ?? '',
          'Kinh độ': p.lng?.toString() ?? '',
        },
        section: 'Địa danh',
      );

  AdminRecord _postRecord(Post p) => AdminRecord(
        p.id,
        {
          'Tiêu đề': p.title,
          'Tác giả': p.author,
          'Danh mục': p.categories.join(', '),
          'Ngày cập nhật': p.date,
          'Mô tả ngắn': p.summary,
          'Nội dung': p.content,
          'Ảnh': p.imageUrl ?? '',
          'Trạng thái': p.status.label,
        },
        section: 'Bài viết',
      );

  AdminRecord _communityRecord(Post p) => AdminRecord(
        p.id,
        {
          'Tiêu đề': p.title,
          'Tác giả': p.author,
          'Danh mục': p.categories.join(', '),
          'Ngày đăng': p.date,
          'Nội dung': p.content,
          'Lượt thích': '${p.likeCount}',
          'Bình luận': '${_comments?.getCommentCount(p.id) ?? 0}',
          'Trạng thái': p.status == PostStatus.hidden ? hidden : visible,
        },
        section: 'Cộng đồng',
      );

  // ---------------------------------------------------------------------------
  // Ghi
  // ---------------------------------------------------------------------------

  void save(String section, AdminRecord? old, Map<String, String> values) {
    String v(String key) => values[key]?.trim() ?? old?.values[key] ?? '';

    switch (section) {
      case 'Địa danh':
        final existing = old == null ? null : _places.byId(old.id);
        final lat = double.tryParse(v('Vĩ độ'));
        final lng = double.tryParse(v('Kinh độ'));
        final base = existing ??
            Place(
              id: '',
              name: '',
              location: '',
              category: '',
              rating: 0,
              reviewCount: 0,
              description: '',
              imageUrl: '',
            );
        _places.savePlace(base.copyWith(
          name: v('Tên'),
          location: v('Tỉnh/thành'),
          category: v('Loại hình'),
          address: v('Địa chỉ').isEmpty ? v('Tỉnh/thành') : v('Địa chỉ'),
          description: v('Mô tả'),
          imageUrl: v('Ảnh'),
          isHidden: v('Trạng thái') == hidden,
          lat: lat,
          lng: lng,
          clearCoordinates: lat == null || lng == null,
        ));
      case 'Tỉnh/thành':
        _places.saveProvince(
          id: old?.id,
          name: v('Tên'),
          description: v('Mô tả'),
        );
      case 'Loại hình':
        _places.saveCategory(
          id: old?.id,
          name: v('Tên'),
          description: v('Mô tả'),
        );
      case 'Bài viết':
        final categories = v('Danh mục')
            .split(',')
            .map((c) => c.trim())
            .where((c) => c.isNotEmpty)
            .toList();
        _posts.saveArticle(
          id: old?.id,
          title: v('Tiêu đề'),
          author: v('Tác giả'),
          date: v('Ngày cập nhật').isEmpty
              ? formatDate(DateTime.now())
              : v('Ngày cập nhật'),
          summary: v('Mô tả ngắn'),
          content: v('Nội dung'),
          categories: categories.isEmpty ? const ['Kinh nghiệm'] : categories,
          imageUrl: v('Ảnh').isEmpty ? null : v('Ảnh'),
          status: PostStatus.fromLabel(v('Trạng thái')),
        );
    }
  }

  /// Tỉnh/thành hoặc loại hình còn địa danh liên kết thì không được xoá.
  bool isLinked(String section, AdminRecord row) => switch (section) {
        'Tỉnh/thành' => _places.placeCountInProvince(row.title) > 0,
        'Loại hình' => _places.placeCountInCategory(row.title) > 0,
        _ => false,
      };

  void remove(String section, AdminRecord row) {
    switch (section) {
      case 'Địa danh':
        _places.removePlace(row.id);
      case 'Tỉnh/thành':
        _places.removeProvince(row.id);
      case 'Loại hình':
        _places.removeCategory(row.id);
      case 'Bài viết' || 'Cộng đồng':
        _posts.removePost(row.id);
        _comments?.removeCommentsForPost(row.id);
      case 'Đánh giá':
        _places.removeReview(row.id);
    }
  }

  /// Bật/tắt trạng thái của một dòng giữa [on] và [off].
  void toggle(
    AdminRecord row, {
    String field = 'Trạng thái',
    String on = visible,
    String off = hidden,
  }) {
    final next = row.values[field] == on ? off : on;
    switch (row.section) {
      case 'Địa danh':
        _places.setPlaceHidden(row.id, next == hidden);
      case 'Đánh giá':
        _places.setReviewHidden(row.id, next == hidden);
      case 'Bài viết':
        _posts.setStatus(row.id, PostStatus.fromLabel(next));
      case 'Cộng đồng':
        _posts.setStatus(
          row.id,
          next == hidden ? PostStatus.hidden : PostStatus.published,
        );
      case 'Tài khoản':
        _accounts.setLocked(row.id, next == locked);
    }
  }
}
