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

  static Future<void> seed(RemoteStore store) async {
    final existingPlaces = await store
        .watchCollection(PlaceProvider.placesPath)
        .first;
    final existingIds = existingPlaces.map((d) => '${d['id']}').toSet();

    await store.setMany(PlaceProvider.provincesPath, {
      for (final (i, p) in sampleProvinces.indexed)
        p.id: {...p.toMap(), 'createdAt': _oldestFirst(i)},
    }, merge: true);

    await store.setMany(PlaceProvider.categoriesPath, {
      for (final (i, c) in sampleCategories.indexed)
        c.id: {...c.toMap(), 'createdAt': _oldestFirst(i)},
    }, merge: true);

    // Địa danh đã có thì giữ trạng thái ẩn/hiện admin đã chọn.
    await store.setMany(PlaceProvider.placesPath, {
      for (final (i, place) in samplePlaces.indexed)
        place.id: {...place.toMap(), 'createdAt': _newestFirst(i)}
          ..removeWhere(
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

    await store.setMany(PlaceProvider.reviewsPath, {
      for (final review in sampleReviews) review.id: review.toMap(),
    }, merge: true);

    await store.setMany(PostProvider.postsPath, {
      for (final (i, post) in samplePosts.indexed)
        post.id: {...post.toMap(), 'createdAt': _newestFirst(i)},
    }, merge: true);

    final comments = <String, Map<String, dynamic>>{};
    void addTree(Comment c, DateTime at) {
      comments[c.id] = {...c.toMap(), 'createdAt': at};
      for (final (j, reply) in c.replies.indexed) {
        addTree(reply, at.add(Duration(seconds: j + 1)));
      }
    }

    for (final (i, c) in sampleComments.indexed) {
      addTree(c, _newestFirst(i));
    }
    await store.setMany(CommentProvider.commentsPath, comments, merge: true);
  }
}
