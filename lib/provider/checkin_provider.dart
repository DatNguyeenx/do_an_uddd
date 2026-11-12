import 'package:flutter/foundation.dart';

import '../models/place.dart';

class CheckInEntry {
  CheckInEntry({required this.place, required this.note})
      : createdAt = DateTime.now();

  final Place place;
  final String note;
  final DateTime createdAt;
}

/// Lịch sử check-in trong bộ nhớ; chưa xác minh GPS và chưa lưu lên server.
class CheckInProvider extends ChangeNotifier {
  final List<CheckInEntry> _entries = [];

  List<CheckInEntry> get entries => List.unmodifiable(_entries);

  int get visitedPlaceCount => _entries.map((e) => e.place.id).toSet().length;

  bool hasVisited(String placeId) =>
      _entries.any((entry) => entry.place.id == placeId);

  void add(Place place, String note) {
    _entries.insert(0, CheckInEntry(place: place, note: note));
    notifyListeners();
  }

  void remove(CheckInEntry entry) {
    _entries.remove(entry);
    notifyListeners();
  }

  /// Xoá lịch sử của phiên (gọi khi đăng xuất).
  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }
}
