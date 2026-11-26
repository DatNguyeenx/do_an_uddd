import '../data/places_data.dart';
import '../data/posts_data.dart';
import '../data/sample_comments.dart';
import '../data/sample_reviews.dart';
import '../data/taxonomy_data.dart';
import '../models/comment.dart';
import '../provider/comment_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';
import 'remote_store.dart';

/// Nạp hoặc cập nhật dữ liệu mẫu (34 tỉnh/thành, loại hình, địa danh, đánh
/// giá, bài viết, bình luận) lên Firestore. Ghi kiểu merge theo id cố định
/// nên chạy lại không tạo bản sao và không xoá dữ liệu người dùng tạo.
///
/// Mục mẫu đã có trên Firestore thì giữ phần người dùng/admin đã thay đổi:
/// lượt thích, lượt lưu, trạng thái bài, ẩn/hiện địa danh và đánh giá.
class SeedService {
  static final _base = DateTime(2026, 9, 1);

  /// Thời điểm giả để giữ đúng thứ tự dữ liệu mẫu khi sắp xếp theo
  /// `createdAt` (mục đầu danh sách là mới nhất).
  static DateTime _newestFirst(int index) =>
      _base.subtract(Duration(minutes: index));
  static DateTime _oldestFirst(int index) =>
      _base.add(Duration(minutes: index));

  /// Id của tỉnh/thành, loại hình do bản dữ liệu mẫu cũ tạo ra
  /// (`province0`, `category3`...), được dọn khi cập nhật.
  static final _legacyId = RegExp(r'^(province|category)\d+$');

  /// Số mục dữ liệu mẫu (địa danh, tỉnh/thành, loại hình) chưa có trên
  /// Firestore, tính từ danh sách id đang có; cộng thêm địa danh mẫu đã có
  /// nhưng còn thiếu ảnh (`placesWithoutImage`) trong khi bản mẫu có ảnh.
  static int missingCount({
    required Iterable<String> placeIds,
    required Iterable<String> provinceIds,
    required Iterable<String> categoryIds,
    Iterable<String> placesWithoutImage = const [],
  }) {
    int missing(Iterable<String> sample, Iterable<String> have) {
      final set = have.toSet();
      return sample.where((id) => !set.contains(id)).length;
    }

    return missing(samplePlaces.map((p) => p.id), placeIds) +
        missing(sampleProvinces.map((p) => p.id), provinceIds) +
        missing(sampleCategories.map((c) => c.id), categoryIds) +
        samplePlaces
            .where(
              (p) =>
                  p.imageUrl.isNotEmpty && placesWithoutImage.contains(p.id),
            )
            .length;
  }

  static Future<Set<String>> _ids(RemoteStore store, String path) async =>
      (await store.watchCollection(path).first)
          .map((d) => '${d['id']}')
          .toSet();

  static Map<String, dynamic> _stamped(
    Map<String, dynamic> data,
    DateTime at,
  ) =>
      {...data, 'createdAt': at, 'updatedAt': at};

  static Future<void> seed(RemoteStore store) async {
    final existingPlaces = await store
        .watchCollection(PlaceProvider.placesPath)
        .first;
    final existingIds = existingPlaces.map((d) => '${d['id']}').toSet();

    await store.setMany(PlaceProvider.provincesPath, {
      for (final (i, p) in sampleProvinces.indexed)
        p.id: _stamped(p.toMap(), _oldestFirst(i)),
    }, merge: true);

    await store.setMany(PlaceProvider.categoriesPath, {
      for (final (i, c) in sampleCategories.indexed)
        c.id: _stamped(c.toMap(), _oldestFirst(i)),
    }, merge: true);

    await store.setMany(PlaceProvider.placesPath, {
      for (final (i, place) in samplePlaces.indexed)
        place.id: _stamped(
          place
              .withTaxonomyIds(
                provinceIdByName(sampleProvinces, place.location),
                categoryIdByName(sampleCategories, place.category),
              )
              .toMap(),
          _newestFirst(i),
        )..removeWhere(
            (k, _) => k == 'isHidden' && existingIds.contains(place.id),
          ),
    }, merge: true);

    // Dọn tỉnh/thành, loại hình của bản mẫu cũ nếu không còn địa danh nào
    // (kể cả địa danh admin tự thêm) dùng tên đó.
    final sampleIds = samplePlaces.map((p) => p.id).toSet();
    final usedProvinces = {
      ...samplePlaces.map((p) => p.location),
      for (final d in existingPlaces)
        if (!sampleIds.contains('${d['id']}')) '${d['location']}',
    };
    final usedCategories = {
      ...samplePlaces.map((p) => p.category),
      for (final d in existingPlaces)
        if (!sampleIds.contains('${d['id']}')) '${d['category']}',
    };
    for (final (path, used) in [
      (PlaceProvider.provincesPath, usedProvinces),
      (PlaceProvider.categoriesPath, usedCategories),
    ]) {
      final docs = await store.watchCollection(path).first;
      for (final d in docs) {
        final id = '${d['id']}';
        final keep =
            sampleProvinces.any((p) => p.id == id) ||
            sampleCategories.any((c) => c.id == id);
        if (!keep && _legacyId.hasMatch(id) && !used.contains(d['name'])) {
          await store.delete(path, id);
        }
      }
    }

    final existingReviews = await _ids(store, PlaceProvider.reviewsPath);
    await store.setMany(PlaceProvider.reviewsPath, {
      for (final review in sampleReviews)
        review.id: review.toMap()
          ..removeWhere(
            (k, _) => k == 'isHidden' && existingReviews.contains(review.id),
          ),
    }, merge: true);

    // Bản cũ ghi likeCount mẫu (124...) mà giữ likedBy thật, nên số lượt
    // thích lệch với mảng. Giờ bài đã có thì không đụng tới lượt thích/lưu
    // và trạng thái; bài mới thì bắt đầu từ 0.
    final existingPosts = await _ids(store, PostProvider.postsPath);
    await store.setMany(PostProvider.postsPath, {
      for (final post in samplePosts)
        post.id: existingPosts.contains(post.id)
            ? (post.toMap()..remove('status'))
            : {
                ...post.toMap(),
                'likeCount': 0,
                'likedBy': <String>[],
                'bookmarkedBy': <String>[],
              },
    }, merge: true);

    final existingComments = await _ids(store, CommentProvider.commentsPath);
    final comments = <String, Map<String, dynamic>>{};
    void addTree(Comment c, DateTime at) {
      comments[c.id] = {
        ...c.toMap(),
        'createdAt': at,
        'updatedAt': at,
        if (!existingComments.contains(c.id)) ...{
          'likeCount': 0,
          'likedBy': <String>[],
        },
      };
      for (final (j, reply) in c.replies.indexed) {
        addTree(reply, at.add(Duration(seconds: j + 1)));
      }
    }

    // Lùi từng phút trong cùng ngày để bình luận cùng ngày vẫn giữ thứ tự
    // của danh sách mẫu khi sắp theo createdAt.
    for (final (i, c) in sampleComments.indexed) {
      final day = c.createdAt ?? _base;
      addTree(c, day.add(const Duration(hours: 12) - Duration(minutes: i)));
    }
    await store.setMany(CommentProvider.commentsPath, comments, merge: true);
  }
}
