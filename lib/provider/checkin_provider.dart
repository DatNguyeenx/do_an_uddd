import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/place.dart';
import '../services/remote_store.dart';
import '../services/write_errors.dart';

class CheckInEntry {
  CheckInEntry({
    required this.place,
    required this.note,
    String? id,
    DateTime? createdAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        id = id ?? 'checkin-${DateTime.now().microsecondsSinceEpoch}';

  final String id;
  final Place place;
  final String note;
  final DateTime createdAt;

  /// Lưu kèm bản tóm tắt địa danh để lịch sử vẫn hiển thị khi địa danh bị
  /// sửa hoặc xoá.
  Map<String, dynamic> toMap() => {
        'placeId': place.id,
        'placeName': place.name,
        'provinceId': place.provinceId,
        'categoryId': place.categoryId,
        'location': place.location,
        'category': place.category,
        'imageUrl': place.imageUrl,
        'note': note,
        'createdAt': createdAt,
      };

  static CheckInEntry fromMap(Map<String, dynamic> m) => CheckInEntry(
        id: '${m['id']}',
        note: '${m['note'] ?? ''}',
        createdAt: readDate(m['createdAt']),
        place: Place(
          id: '${m['placeId'] ?? ''}',
          name: '${m['placeName'] ?? ''}',
          provinceId: m['provinceId'] as String?,
          categoryId: m['categoryId'] as String?,
          location: '${m['location'] ?? ''}',
          category: '${m['category'] ?? ''}',
          rating: 0,
          reviewCount: 0,
          description: '',
          imageUrl: '${m['imageUrl'] ?? ''}',
        ),
      );
}

/// Lịch sử check-in; vị trí đã được [CheckInVerifier] kiểm tra trước khi
/// gọi [add]. Có [RemoteStore] thì lưu ở
/// `users/{uid}/checkins`, không thì chỉ trong bộ nhớ.
class CheckInProvider extends ChangeNotifier {
  CheckInProvider({this._store});

  final RemoteStore? _store;
  final List<CheckInEntry> _entries = [];
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  String? _uid;

  String _path(String uid) => 'users/$uid/checkins';

  List<CheckInEntry> get entries => List.unmodifiable(_entries);

  int get visitedPlaceCount => _entries.map((e) => e.place.id).toSet().length;

  bool hasVisited(String placeId) =>
      _entries.any((entry) => entry.place.id == placeId);

  /// Gắn lịch sử của người dùng [uid]; `null` là khách.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _entries.clear();
    final store = _store;
    if (store != null && uid != null) {
      _sub = store.watchCollection(_path(uid)).listen((docs) {
        _entries
          ..clear()
          ..addAll(docs.map(CheckInEntry.fromMap))
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      }, onError: (Object e) => debugPrint('CheckInProvider: $e'));
    }
    notifyListeners();
  }

  void _onWriteError(Object e) {
    debugPrint('CheckInProvider: $e');
    WriteErrors.report(e);
  }

  void add(Place place, String note) {
    final entry = CheckInEntry(place: place, note: note);
    _entries.insert(0, entry);
    final uid = _uid;
    if (_store != null && uid != null) {
      _store.set(_path(uid), entry.id, entry.toMap()).catchError(
            _onWriteError,
          );
    }
    notifyListeners();
  }

  void remove(CheckInEntry entry) {
    _entries.remove(entry);
    final uid = _uid;
    if (_store != null && uid != null) {
      _store.delete(_path(uid), entry.id).catchError(
            _onWriteError,
          );
    }
    notifyListeners();
  }

  /// Xoá lịch sử khỏi máy khi đăng xuất (bản Firestore vẫn giữ trên server).
  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
