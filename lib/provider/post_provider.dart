import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/posts_data.dart';
import '../models/app_notification.dart';
import '../services/remote_store.dart';
import '../utils/text_utils.dart';
import 'notification_provider.dart';

/// Bài viết cẩm nang (admin quản lý) và bài cộng đồng (người dùng đăng).
///
/// Có [RemoteStore] thì đọc/ghi collection `posts` của Firestore; lượt thích
/// và lượt lưu theo từng người nằm ở mảng `likedBy`, `bookmarkedBy`.
class PostProvider extends ChangeNotifier {
  PostProvider({
    List<Post>? posts,
    bool seedCommunity = true,
    this._store,
    this._notifications,
  })
      // copyWith tạo bản sao để lượt thích/lưu không sửa dữ liệu mẫu dùng chung.
      : _posts = _store == null
            ? (posts ?? samplePosts).map((p) => p.copyWith()).toList()
            : [] {
    if (_store == null) {
      if (seedCommunity) _posts.addAll(_demoCommunityPosts());
    } else {
      _sub = _store.watchCollection(postsPath).listen(_onSnapshot, onError: _onError);
    }
  }

  static const postsPath = 'posts';

  final RemoteStore? _store;
  final NotificationProvider? _notifications;
  final List<Post> _posts;
  final Map<String, Set<String>> _likedBy = {};
  final Map<String, Set<String>> _bookmarkedBy = {};
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  String? _uid;
  int _idSeed = 0;

  /// Lỗi đồng bộ gần nhất (vd: mất mạng, bị Security Rules từ chối).
  Object? lastError;

  void _onSnapshot(List<Map<String, dynamic>> docs) {
    int key(Map<String, dynamic> m) =>
        readDate(m['createdAt'])?.millisecondsSinceEpoch ?? 0;
    final sorted = List.of(docs)..sort((a, b) => key(b) - key(a));
    _posts.clear();
    _likedBy.clear();
    _bookmarkedBy.clear();
    for (final m in sorted) {
      final post = Post.fromMap(m);
      _likedBy[post.id] = readStringList(m['likedBy']).toSet();
      _bookmarkedBy[post.id] = readStringList(m['bookmarkedBy']).toSet();
      _posts.add(post);
    }
    _applyUserFlags();
    notifyListeners();
  }

  void _applyUserFlags() {
    if (_store == null) return;
    for (final post in _posts) {
      post.isLiked = _uid != null && (_likedBy[post.id]?.contains(_uid) ?? false);
      post.isBookMarked =
          _uid != null && (_bookmarkedBy[post.id]?.contains(_uid) ?? false);
    }
  }

  void _onError(Object error) {
    lastError = error;
    debugPrint('PostProvider: $error');
    notifyListeners();
  }

  void _write(Future<void> Function(RemoteStore store) action) {
    final store = _store;
    if (store == null) return;
    action(store).catchError(_onError);
  }

  /// Gắn người dùng hiện tại để tính lượt thích/lưu của họ; `null` là khách.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _applyUserFlags();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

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

  Iterable<Post> get _visible => _posts.where((p) =>
      p.isCommunity ? p.status != PostStatus.hidden : p.isPublished);

  /// Số bài (cẩm nang + cộng đồng đang hiện) người dùng hiện tại đã thích.
  int get likedCount => _visible.where((p) => p.isLiked).length;

  /// Số bài người dùng hiện tại đã lưu.
  int get bookmarkedCount => _visible.where((p) => p.isBookMarked).length;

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
    if (post.isLiked && post.isCommunity) {
      _notifications?.notify(
        recipientId: post.authorId,
        type: NotificationType.postLike,
        targetType: NotificationTarget.post,
        targetId: post.id,
        sourceId: post.id,
        message: post.title,
      );
    }
    final uid = _uid;
    if (uid != null) {
      final liked = post.isLiked;
      final likers = _likedBy[postId] ??= {};
      liked ? likers.add(uid) : likers.remove(uid);
      _write((s) => s.toggleInArray(
            postsPath,
            postId,
            arrayField: 'likedBy',
            value: uid,
            add: liked,
            counter: 'likeCount',
          ));
    }
    notifyListeners();
  }

  void toggleBookmark(String postId) {
    final post = byId(postId);
    if (post == null) return;
    post.isBookMarked = !post.isBookMarked;
    final uid = _uid;
    if (uid != null) {
      final saved = post.isBookMarked;
      final savers = _bookmarkedBy[postId] ??= {};
      saved ? savers.add(uid) : savers.remove(uid);
      _write((s) => s.toggleInArray(
            postsPath,
            postId,
            arrayField: 'bookmarkedBy',
            value: uid,
            add: saved,
          ));
    }
    notifyListeners();
  }

  Map<String, dynamic> _newDoc(Post post) => {
        ...post.toMap(),
        'createdAt': DateTime.now(),
        'likedBy': <String>[],
        'bookmarkedBy': <String>[],
      };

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
    _write((s) => s.set(postsPath, post.id, _newDoc(post)));
    notifyListeners();
    return post;
  }

  void deleteCommunityPost(String postId) {
    final before = _posts.length;
    _posts.removeWhere((post) => post.id == postId && post.isCommunity);
    if (_posts.length != before) _write((s) => s.delete(postsPath, postId));
    notifyListeners();
  }

  /// Đổi tên tác giả trên các bài của [authorId] (khi sửa hồ sơ).
  void renameAuthor(String authorId, String newName) {
    final changed = <String, Map<String, dynamic>>{};
    for (var i = 0; i < _posts.length; i++) {
      if (_posts[i].authorId == authorId && _posts[i].author != newName) {
        _posts[i] = _posts[i].copyWith(author: newName);
        changed[_posts[i].id] = {'author': newName};
      }
    }
    if (changed.isEmpty) return;
    _write((s) => s.setMany(postsPath, changed, merge: true));
    notifyListeners();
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
      _write((s) => s.set(postsPath, post.id, _newDoc(post)));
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
    _write((s) => s.set(
          postsPath,
          updated.id,
          {
            for (final e in updated.toMap().entries)
              if (e.key != 'likeCount' && e.key != 'createdAt') e.key: e.value,
          },
          merge: true,
        ));
    notifyListeners();
    return updated;
  }

  void setStatus(String postId, PostStatus status) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    final before = _posts[index];
    _posts[index] = before.copyWith(status: status);
    if (status == PostStatus.hidden &&
        before.status != PostStatus.hidden &&
        before.isCommunity) {
      _notifications?.notify(
        recipientId: before.authorId,
        type: NotificationType.contentHidden,
        targetType: NotificationTarget.post,
        targetId: before.id,
        sourceId: before.id,
        message: before.title,
      );
    }
    _write((s) => s.update(postsPath, postId, {'status': status.name}));
    notifyListeners();
  }

  void removePost(String postId) {
    _posts.removeWhere((p) => p.id == postId);
    _write((s) => s.delete(postsPath, postId));
    notifyListeners();
  }

  /// Xoá dữ liệu gắn với phiên đăng nhập khỏi máy. Bản Firestore chỉ bỏ cờ
  /// hiển thị (lượt thích vẫn lưu trên server); bản demo bỏ thích/lưu.
  void clearSession() {
    if (_store != null) {
      bindUser(null);
      return;
    }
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
