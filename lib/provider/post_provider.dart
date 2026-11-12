import 'package:flutter/foundation.dart';

import '../data/posts_data.dart';
import '../utils/text_utils.dart';

/// Bài viết cẩm nang (admin quản lý) và bài cộng đồng (người dùng đăng).
/// Dữ liệu chỉ nằm trong bộ nhớ.
class PostProvider extends ChangeNotifier {
  PostProvider({List<Post>? posts, bool seedCommunity = true})
      // copyWith tạo bản sao để lượt thích/lưu không sửa dữ liệu mẫu dùng chung.
      : _posts = (posts ?? samplePosts).map((p) => p.copyWith()).toList() {
    if (seedCommunity) _posts.addAll(_demoCommunityPosts());
  }

  final List<Post> _posts;
  int _idSeed = 0;

  static List<Post> _demoCommunityPosts() {
    final date = formatDate(DateTime.now());
    return [
      Post(
        id: 'community-demo-1',
        title: 'Mọi người thường đi Hội An vào thời điểm nào?',
        author: 'Minh Anh',
        date: date,
        summary: 'Mình đang lên lịch đi Hội An và muốn hỏi kinh nghiệm chọn thời gian.',
        content:
            'Mình đang lên lịch đi Hội An lần đầu. Mọi người thường đi tháng nào để trời dễ chịu và phố cổ không quá đông?',
        categories: ['Hỏi đáp'],
        likeCount: 3,
        isCommunity: true,
      ),
      Post(
        id: 'community-demo-2',
        title: 'Một buổi sáng yên bình ở Đà Lạt',
        author: 'Thu Hà',
        date: date,
        summary: 'Chia sẻ một góc nhỏ trong chuyến đi gần đây.',
        content:
            'Buổi sáng ở Đà Lạt, đi bộ quanh hồ rồi ghé một quán cà phê nhỏ. Không cần lịch trình dày đặc, chậm lại một chút cũng đủ thấy chuyến đi đáng nhớ.',
        categories: ['Kinh nghiệm'],
        likeCount: 8,
        isCommunity: true,
      ),
      Post(
        id: 'community-demo-3',
        title: 'Gợi ý món ngon khi ghé Huế',
        author: 'Quốc Bảo',
        date: date,
        summary: 'Một vài món mình đã thử trong chuyến đi.',
        content:
            'Ngoài bún bò, mình rất thích cơm hến và bánh bèo ở Huế. Quán nhỏ trong hẻm cũng có nhiều món ngon, mọi người nhớ hỏi giá trước khi gọi nhé.',
        categories: ['Ẩm thực'],
        likeCount: 5,
        isCommunity: true,
      ),
    ];
  }

  /// Tất cả bài viết (cả cẩm nang lẫn cộng đồng, mọi trạng thái).
  List<Post> get posts => List.unmodifiable(_posts);

  /// Bài cẩm nang đã xuất bản — người dùng chỉ thấy các bài này.
  List<Post> get articles => _posts
      .where((p) => !p.isCommunity && p.isPublished)
      .toList(growable: false);

  /// Tất cả bài cẩm nang, mọi trạng thái (dùng cho admin).
  List<Post> get allArticles =>
      _posts.where((p) => !p.isCommunity).toList(growable: false);

  /// Bài cộng đồng người dùng được thấy (admin chưa ẩn).
  List<Post> get communityPosts => _posts
      .where((p) => p.isCommunity && p.status != PostStatus.hidden)
      .toList(growable: false);

  /// Tất cả bài cộng đồng, kể cả bài bị ẩn (dùng cho admin kiểm duyệt).
  List<Post> get allCommunityPosts =>
      _posts.where((p) => p.isCommunity).toList(growable: false);

  Post? byId(String id) {
    for (final post in _posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  void toggleLike(String postId) {
    final post = byId(postId);
    if (post == null) return;
    post.isLiked = !post.isLiked;
    post.likeCount += post.isLiked ? 1 : -1;
    notifyListeners();
  }

  void toggleBookmark(String postId) {
    final post = byId(postId);
    if (post == null) return;
    post.isBookMarked = !post.isBookMarked;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Cộng đồng
  // ---------------------------------------------------------------------------

  Post addCommunityPost({
    required String author,
    required String title,
    required String content,
    required String category,
    String? authorId,
  }) {
    final text = content.trim();
    final post = Post(
      id: 'community-${DateTime.now().microsecondsSinceEpoch}-${_idSeed++}',
      title: title.trim(),
      author: author,
      authorId: authorId,
      date: formatDate(DateTime.now()),
      summary: text.length > 160 ? '${text.substring(0, 160)}…' : text,
      content: text,
      categories: [category],
      likeCount: 0,
      isCommunity: true,
    );
    _posts.insert(0, post);
    notifyListeners();
    return post;
  }

  void deleteCommunityPost(String postId) {
    _posts.removeWhere((post) => post.id == postId && post.isCommunity);
    notifyListeners();
  }

  /// Đổi tên tác giả trên các bài của [authorId] (khi sửa hồ sơ).
  void renameAuthor(String authorId, String newName) {
    var changed = false;
    for (var i = 0; i < _posts.length; i++) {
      if (_posts[i].authorId == authorId && _posts[i].author != newName) {
        _posts[i] = _posts[i].copyWith(author: newName);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Quản trị bài cẩm nang
  // ---------------------------------------------------------------------------

  /// Thêm mới nếu [id] null, ngược lại cập nhật (giữ lượt thích/lưu).
  Post saveArticle({
    String? id,
    required String title,
    required String author,
    required String date,
    required String summary,
    required String content,
    required List<String> categories,
    String? imageUrl,
    PostStatus status = PostStatus.published,
  }) {
    final index = id == null ? -1 : _posts.indexWhere((p) => p.id == id);
    if (index == -1) {
      final post = Post(
        id: id ?? 'article-${DateTime.now().microsecondsSinceEpoch}-${_idSeed++}',
        title: title,
        author: author,
        date: date,
        summary: summary,
        content: content,
        categories: categories,
        imageUrl: imageUrl,
        status: status,
        likeCount: 0,
      );
      _posts.insert(0, post);
      notifyListeners();
      return post;
    }
    final updated = _posts[index].copyWith(
      title: title,
      author: author,
      date: date,
      summary: summary,
      content: content,
      categories: categories,
      imageUrl: imageUrl,
      status: status,
    );
    _posts[index] = updated;
    notifyListeners();
    return updated;
  }

  void setStatus(String postId, PostStatus status) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(status: status);
    notifyListeners();
  }

  void removePost(String postId) {
    _posts.removeWhere((p) => p.id == postId);
    notifyListeners();
  }

  /// Xoá dữ liệu gắn với phiên đăng nhập: lượt thích và lượt lưu.
  void clearSession() {
    for (final post in _posts) {
      if (post.isLiked) {
        post.isLiked = false;
        post.likeCount -= 1;
      }
      post.isBookMarked = false;
    }
    notifyListeners();
  }
}
