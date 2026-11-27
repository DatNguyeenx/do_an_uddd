import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/sample_comments.dart';
import '../models/app_notification.dart';
import '../models/comment.dart';
import '../services/remote_store.dart';
import '../services/write_errors.dart';
import 'notification_provider.dart';

/// Bình luận và trả lời của bài viết.
///
/// Có [RemoteStore] thì đọc/ghi collection `comments` (lưu phẳng, trả lời
/// liên kết bằng `parentId`, lượt thích theo người ở mảng `likedBy`).
class CommentProvider extends ChangeNotifier {
  CommentProvider({this._store, this._notifications})
      // Sao chép sâu dữ liệu mẫu để like/reply không sửa bản dùng chung.
      : _comments = _store == null ? sampleComments.map(_clone).toList() : [] {
    _sub = _store?.watchCollection(commentsPath).listen(_onSnapshot,
        onError: (Object e) => debugPrint('CommentProvider: $e'));
  }

  static const commentsPath = 'comments';

  final RemoteStore? _store;
  final NotificationProvider? _notifications;
  final List<Comment> _comments;
  final Map<String, Set<String>> _likedBy = {};
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  String _currentAuthorName = 'Nguyễn Văn X';
  String? _currentAuthorId;
  int _idSeed = 0;

  static Comment _clone(Comment c) =>
      c.copyWith(replies: c.replies.map(_clone).toList());

  String get currentAuthorName => _currentAuthorName;
  List<Comment> get comments => _comments;

  void _onSnapshot(List<Map<String, dynamic>> docs) {
    int key(Comment c) => c.createdAt?.millisecondsSinceEpoch ?? 0;
    final all = <String, Comment>{};
    _likedBy.clear();
    for (final m in docs) {
      final c = Comment.fromMap(m);
      _likedBy[c.id] = readStringList(m['likedBy']).toSet();
      c.isLiked = _currentAuthorId != null &&
          _likedBy[c.id]!.contains(_currentAuthorId);
      all[c.id] = c;
    }
    final roots = <Comment>[];
    for (final c in all.values) {
      final parent = c.parentId == null ? null : all[c.parentId];
      if (parent == null) {
        roots.add(c);
      } else {
        parent.replies.add(c);
      }
    }
    for (final c in all.values) {
      c.replies.sort((a, b) => key(a) - key(b));
    }
    roots.sort((a, b) => key(b) - key(a));
    _comments
      ..clear()
      ..addAll(roots);
    notifyListeners();
  }

  void _write(Future<void> Function(RemoteStore store) action) {
    final store = _store;
    if (store == null) return;
    action(store).catchError((Object e) {
      debugPrint('CommentProvider: $e');
      WriteErrors.report(e);
    });
  }

  /// Đặt người bình luận hiện tại khi đăng nhập/đăng xuất (không đổi bình
  /// luận cũ).
  void setCurrentAuthor(String name, {String? authorId}) {
    _currentAuthorName = name;
    if (_currentAuthorId == authorId) return;
    _currentAuthorId = authorId;
    if (_store != null) {
      void mark(List<Comment> list) {
        for (final c in list) {
          c.isLiked =
              authorId != null && (_likedBy[c.id]?.contains(authorId) ?? false);
          mark(c.replies);
        }
      }

      mark(_comments);
      notifyListeners();
    }
  }

  /// Đổi tên tác giả khi sửa hồ sơ: bản Firestore đổi theo `authorId`, bản
  /// demo đổi theo tên cũ.
  void updateGlobalAuthorName(String newName) {
    if (_currentAuthorName == newName) return;
    final oldName = _currentAuthorName;
    final authorId = _currentAuthorId;
    _currentAuthorName = newName;
    final changed = <String, Map<String, dynamic>>{};

    void rename(List<Comment> list) {
      for (var i = 0; i < list.length; i++) {
        final c = list[i];
        final mine = _store == null
            ? c.author == oldName
            : authorId != null && c.authorId == authorId;
        if (mine) {
          list[i] = c.copyWith(author: newName);
          changed[c.id] = {'author': newName};
        }
        rename(list[i].replies);
      }
    }

    rename(_comments);
    if (changed.isNotEmpty) {
      _write((s) => s.setMany(commentsPath, changed, merge: true));
    }
    notifyListeners();
  }

  /// Bình luận cấp 1 của bài viết.
  List<Comment> getCommentsByPostId(String postId) => _comments
      .where((c) => c.postId == postId && c.parentId == null)
      .toList();

  /// Tổng số bình luận (gồm mọi cấp trả lời) của bài viết.
  int getCommentCount(String postId) {
    int countTree(Comment comment) =>
        1 + comment.replies.fold<int>(0, (sum, reply) => sum + countTree(reply));
    return _comments
        .where((c) => c.postId == postId)
        .fold<int>(0, (sum, comment) => sum + countTree(comment));
  }

  /// Số bình luận (gồm cả trả lời) do tài khoản [authorId] viết.
  int countByAuthor(String authorId) {
    int count(List<Comment> list) => list.fold<int>(
          0,
          (sum, c) =>
              sum + (c.authorId == authorId ? 1 : 0) + count(c.replies),
        );
    return count(_comments);
  }

  void removeCommentsForPost(String postId) {
    final ids = <String>[];
    void collect(Iterable<Comment> list) {
      for (final c in list) {
        ids.add(c.id);
        collect(c.replies);
      }
    }

    collect(_comments.where((c) => c.postId == postId));
    if (ids.isEmpty) return;
    _comments.removeWhere((comment) => comment.postId == postId);
    _write((s) async {
      for (final id in ids) {
        await s.delete(commentsPath, id);
      }
    });
    notifyListeners();
  }

  /// Thêm bình luận mới hoặc trả lời ([parentId]) bằng tên người dùng hiện tại.
  void addComment({
    required String postId,
    required String content,
    String? parentId,
  }) {
    final newComment = Comment(
      // Thêm bộ đếm để hai bình luận gửi trong cùng mili-giây không trùng id.
      id: '${DateTime.now().millisecondsSinceEpoch}-${_idSeed++}',
      postId: postId,
      author: _currentAuthorName,
      authorId: _currentAuthorId,
      content: content,
      createdAt: DateTime.now(),
      parentId: parentId,
    );

    if (parentId == null) {
      _comments.insert(0, newComment);
    } else {
      final parent = _findCommentById(_comments, parentId);
      parent?.replies.add(newComment);
      _notifications?.notify(
        recipientId: parent?.authorId,
        type: NotificationType.commentReply,
        targetType: NotificationTarget.comment,
        targetId: newComment.id,
        sourceId: newComment.id,
        postId: postId,
        message: content,
      );
    }
    _write((s) => s.set(commentsPath, newComment.id, {
          ...newComment.toMap(),
          'likeCount': 0,
          'likedBy': <String>[],
        }));
    notifyListeners();
  }

  /// Thả tim / bỏ tim bình luận hoặc trả lời.
  void toggleLikeComment(String commentId) {
    final target = _findCommentById(_comments, commentId);
    if (target == null) return;
    target.isLiked = !target.isLiked;
    target.likeCount += target.isLiked ? 1 : -1;
    if (target.isLiked) {
      _notifications?.notify(
        recipientId: target.authorId,
        type: NotificationType.commentLike,
        targetType: NotificationTarget.comment,
        targetId: target.id,
        sourceId: target.id,
        postId: target.postId,
        message: target.content,
      );
    }
    final uid = _currentAuthorId;
    if (uid != null) {
      final liked = target.isLiked;
      final set = _likedBy[commentId] ??= {};
      if (liked) {
        set.add(uid);
      } else {
        set.remove(uid);
      }
      _write((s) => s.toggleInArray(
            commentsPath,
            commentId,
            arrayField: 'likedBy',
            value: uid,
            add: liked,
            counter: 'likeCount',
          ));
    }
    notifyListeners();
  }

  Comment? _findCommentById(List<Comment> list, String id) {
    for (final comment in list) {
      if (comment.id == id) return comment;
      final found = _findCommentById(comment.replies, id);
      if (found != null) return found;
    }
    return null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
