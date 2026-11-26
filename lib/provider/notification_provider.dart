import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../services/remote_store.dart';

/// Thông báo trong app của người đang đăng nhập.
///
/// Có [RemoteStore] thì đọc/ghi `users/{uid}/notifications`; không thì giữ
/// thông báo của mọi người dùng trong bộ nhớ.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({this._store});

  final RemoteStore? _store;
  final Map<String, List<AppNotification>> _memory = {};
  final List<AppNotification> _remote = [];
  final Set<String> _sent = {};
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  String? _uid;
  String _name = '';

  static String path(String uid) => 'users/$uid/notifications';

  String? get userId => _uid;

  List<AppNotification> get _list => _store != null
      ? _remote
      : _uid == null
          ? <AppNotification>[]
          : _memory.putIfAbsent(_uid!, () => []);

  List<AppNotification> get items => List.unmodifiable(_list);

  int get unreadCount => _list.where((n) => !n.read).length;

  /// Gắn người dùng [uid] (tên [name] dùng khi gửi thông báo); `null` là khách.
  void bindUser(String? uid, {String name = ''}) {
    _name = name;
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _remote.clear();
    _sent.clear();
    final store = _store;
    if (store != null && uid != null) {
      _sub = store.watchCollection(path(uid)).listen((docs) {
        _remote
          ..clear()
          ..addAll(docs.map(AppNotification.fromMap).nonNulls)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      }, onError: (Object e) => debugPrint('NotificationProvider: $e'));
    }
    notifyListeners();
  }

  void _write(Future<void> Function(RemoteStore store) action) {
    final store = _store;
    if (store == null) return;
    action(store).catchError((Object e) => debugPrint('NotificationProvider: $e'));
  }

  /// Gửi thông báo tới [recipientId] thay mặt người đang đăng nhập.
  ///
  /// [sourceId] là nội dung gây ra thông báo (bình luận, bài viết, đánh giá);
  /// mỗi người chỉ tạo một thông báo cho mỗi cặp loại + nội dung, nên thích
  /// rồi bỏ thích liên tục không sinh thông báo trùng.
  void notify({
    required String? recipientId,
    required NotificationType type,
    required NotificationTarget targetType,
    required String targetId,
    required String sourceId,
    String? postId,
    String message = '',
  }) {
    final actor = _uid;
    if (actor == null || recipientId == null || recipientId.isEmpty) return;
    if (recipientId == actor) return;
    final id = '${type.key}_${sourceId}_$actor';
    if (!_sent.add(id)) return;
    final inbox = _memory[recipientId];
    if (_store == null && (inbox?.any((n) => n.id == id) ?? false)) return;
    final notification = AppNotification(
      id: id,
      type: type,
      actorId: actor,
      actorName: _name,
      targetType: targetType,
      targetId: targetId,
      postId: postId,
      message: message.length > 120 ? '${message.substring(0, 120)}…' : message,
    );
    if (_store == null) {
      _memory.putIfAbsent(recipientId, () => []).insert(0, notification);
      return;
    }
    _write((s) => s.set(path(recipientId), id, notification.toMap()));
  }

  void markRead(String id) {
    final n = _find(id);
    if (n == null || n.read) return;
    n.read = true;
    final uid = _uid;
    if (uid != null) _write((s) => s.update(path(uid), id, {'read': true}));
    notifyListeners();
  }

  void markAllRead() {
    final unread = _list.where((n) => !n.read).toList();
    if (unread.isEmpty) return;
    for (final n in unread) {
      n.read = true;
    }
    final uid = _uid;
    if (uid != null) {
      _write((s) async {
        for (final n in unread) {
          await s.update(path(uid), n.id, {'read': true});
        }
      });
    }
    notifyListeners();
  }

  void delete(String id) {
    final list = _list;
    final before = list.length;
    list.removeWhere((n) => n.id == id);
    if (list.length == before) return;
    final uid = _uid;
    if (uid != null) _write((s) => s.delete(path(uid), id));
    notifyListeners();
  }

  /// Bỏ thông báo khỏi máy khi đăng xuất (bản Firestore vẫn giữ trên server).
  void clear() => bindUser(null);

  AppNotification? _find(String id) {
    for (final n in _list) {
      if (n.id == id) return n;
    }
    return null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
