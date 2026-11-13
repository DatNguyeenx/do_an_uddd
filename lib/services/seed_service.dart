import '../data/places_data.dart';
import '../data/posts_data.dart';
import '../data/sample_comments.dart';
import '../data/sample_reviews.dart';
import '../models/comment.dart';
import '../provider/comment_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';
import 'remote_store.dart';

/// Nạp dữ liệu mẫu (15 địa danh, tỉnh/thành, loại hình, đánh giá, 20 bài
/// viết, bình luận) lên Firestore. Ghi kiểu merge nên không xoá dữ liệu
/// đang có; id trùng với dữ liệu mẫu nên chạy lại không tạo bản sao.
class SeedService {
  static final _base = DateTime(2026, 9, 1);

  /// Thời điểm giả để giữ đúng thứ tự dữ liệu mẫu khi sắp xếp theo
  /// `createdAt` (mục đầu danh sách là mới nhất).
  static DateTime _newestFirst(int index) =>
      _base.subtract(Duration(minutes: index));
  static DateTime _oldestFirst(int index) => _base.add(Duration(minutes: index));

  static Future<void> seed(RemoteStore store) async {
    final provinces = samplePlaces.map((p) => p.location).toSet().toList();
    final categories = samplePlaces.map((p) => p.category).toSet().toList();

    await store.setMany(PlaceProvider.provincesPath, {
      for (final (i, name) in provinces.indexed)
        'province$i': {
          'name': name,
          'description': 'Điểm đến tại $name',
          'createdAt': _oldestFirst(i),
        },
    }, merge: true);

    await store.setMany(PlaceProvider.categoriesPath, {
      for (final (i, name) in categories.indexed)
        'category$i': {
          'name': name,
          'description': 'Các điểm du lịch ${name.toLowerCase()} nổi bật',
          'createdAt': _oldestFirst(i),
        },
    }, merge: true);

    await store.setMany(PlaceProvider.placesPath, {
      for (final (i, place) in samplePlaces.indexed)
        place.id: {...place.toMap(), 'createdAt': _newestFirst(i)},
    }, merge: true);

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
