import 'dart:convert';

import '../models/post.dart';
import '../models/taxonomy.dart';
import '../provider/comment_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';
import '../utils/text_utils.dart';
import 'remote_store.dart';

/// Thay đổi cần ghi cho một tài liệu.
class DocChange {
  DocChange({
    required this.path,
    required this.id,
    required this.original,
    required this.set,
    required this.remove,
    required this.reasons,
  });

  final String path;
  final String id;

  /// Bản gốc trước khi đổi, dùng để sao lưu.
  final Map<String, dynamic> original;
  final Map<String, dynamic> set;
  final List<String> remove;

  /// Mô tả ngắn từng loại thay đổi, để đếm ở bước xem trước.
  final List<String> reasons;
}

/// Kết quả quét: những gì sẽ đổi, chưa ghi gì.
class MigrationPlan {
  MigrationPlan(this.changes, this.warnings);

  final List<DocChange> changes;

  /// Những chỗ công cụ không tự sửa được (ví dụ tên tỉnh không khớp).
  final List<String> warnings;

  int get total => changes.length;
  bool get isEmpty => changes.isEmpty;

  /// Số tài liệu đổi theo collection.
  Map<String, int> get countByPath {
    final result = <String, int>{};
    for (final c in changes) {
      result[c.path] = (result[c.path] ?? 0) + 1;
    }
    return result;
  }

  /// Số lần gặp mỗi loại thay đổi, theo collection.
  Map<String, Map<String, int>> get countByReason {
    final result = <String, Map<String, int>>{};
    for (final c in changes) {
      final byReason = result.putIfAbsent(c.path, () => {});
      for (final r in c.reasons) {
        byReason[r] = (byReason[r] ?? 0) + 1;
      }
    }
    return result;
  }

  /// Bản gốc của mọi tài liệu sẽ đổi, dạng JSON (ngày thành chuỗi ISO).
  String backupJson({DateTime? at}) {
    final grouped = <String, Map<String, dynamic>>{};
    for (final c in changes) {
      grouped.putIfAbsent(c.path, () => {})[c.id] = {
        for (final e in c.original.entries)
          if (e.key != 'id') e.key: e.value,
      };
    }
    return const JsonEncoder.withIndent('  ', _toJson).convert({
      'createdAt': (at ?? DateTime.now()).toIso8601String(),
      'documents': grouped,
    });
  }

  static Object? _toJson(Object? value) =>
      value is DateTime ? value.toIso8601String() : '$value';
}

/// Chuyển dữ liệu Firestore sang lược đồ v2 (docs/08).
///
/// Chỉ vá tài liệu đã có, không tạo mới, và bản vá chỉ chứa trường còn khác
/// giá trị đích, nên chạy lại bao nhiêu lần cũng không sinh trùng; lần sau
/// quét ra 0 thay đổi. `users` và collection con của `users` không đụng tới.
class MigrationService {
  MigrationService(this._store, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final RemoteStore _store;
  final DateTime Function() _clock;

  static const _paths = [
    PlaceProvider.provincesPath,
    PlaceProvider.categoriesPath,
    PlaceProvider.placesPath,
    PlaceProvider.reviewsPath,
    PostProvider.postsPath,
    CommentProvider.commentsPath,
  ];

  Future<MigrationPlan> scan() async {
    final data = <String, List<Map<String, dynamic>>>{};
    for (final path in _paths) {
      data[path] = await _store.watchCollection(path).first;
    }
    return plan(data, _clock());
  }

  /// Ghi theo [plan]. Gọi sau khi người dùng đã sao lưu.
  Future<void> apply(MigrationPlan plan) async {
    final byPath =
        <String, Map<String, ({Map<String, dynamic> set, List<String> remove})>>{};
    for (final c in plan.changes) {
      byPath.putIfAbsent(c.path, () => {})[c.id] =
          (set: c.set, remove: c.remove);
    }
    for (final e in byPath.entries) {
      await _store.patchMany(e.key, e.value);
    }
  }

  /// Phần tính toán thuần, tách ra để test với dữ liệu giả.
  static MigrationPlan plan(
    Map<String, List<Map<String, dynamic>>> data,
    DateTime now,
  ) {
    final changes = <DocChange>[];
    final warnings = <String>[];
    List<Map<String, dynamic>> docs(String path) => data[path] ?? const [];

    final provinces = docs(PlaceProvider.provincesPath)
        .map(Province.fromMap)
        .toList();
    final categories = docs(PlaceProvider.categoriesPath)
        .map(PlaceCategory.fromMap)
        .toList();

    void add(
      String path,
      Map<String, dynamic> doc,
      Map<String, dynamic> set,
      List<String> remove,
      List<String> reasons,
    ) {
      if (set.isEmpty && remove.isEmpty) return;
      changes.add(DocChange(
        path: path,
        id: '${doc['id']}',
        original: doc,
        set: set,
        remove: remove,
        reasons: reasons,
      ));
    }

    /// Thêm createdAt/updatedAt còn thiếu. [fallback] là ngày dùng khi thiếu
    /// createdAt.
    void stamp(
      Map<String, dynamic> doc,
      Map<String, dynamic> set,
      List<String> reasons,
      DateTime fallback,
    ) {
      final created = readDate(doc['createdAt']);
      if (created == null) {
        set['createdAt'] = fallback;
        reasons.add('thêm createdAt');
      }
      if (readDate(doc['updatedAt']) == null) {
        set['updatedAt'] = created ?? fallback;
        reasons.add('thêm updatedAt');
      }
    }

    /// likeCount = số phần tử likedBy (bỏ uid trùng nếu có).
    void likes(
      Map<String, dynamic> doc,
      Map<String, dynamic> set,
      List<String> reasons,
    ) {
      final raw = doc['likedBy'];
      final likedBy = readStringList(raw);
      final unique = likedBy.toSet().toList();
      if (raw is! List || unique.length != likedBy.length) {
        set['likedBy'] = unique;
        reasons.add('chuẩn hoá likedBy');
      }
      if (doc['likeCount'] != unique.length) {
        set['likeCount'] = unique.length;
        reasons.add('sửa likeCount');
      }
    }

    for (final path in [
      PlaceProvider.provincesPath,
      PlaceProvider.categoriesPath,
    ]) {
      for (final doc in docs(path)) {
        final set = <String, dynamic>{};
        final reasons = <String>[];
        stamp(doc, set, reasons, now);
        add(path, doc, set, const [], reasons);
      }
    }

    for (final doc in docs(PlaceProvider.placesPath)) {
      final set = <String, dynamic>{};
      final reasons = <String>[];
      for (final (field, nameField, find, label) in [
        (
          'provinceId',
          'location',
          (String n) => provinceIdByName(provinces, n),
          'tỉnh/thành',
        ),
        (
          'categoryId',
          'category',
          (String n) => categoryIdByName(categories, n),
          'loại hình',
        ),
      ]) {
        final current = doc[field];
        if (current is String && current.isNotEmpty) continue;
        final name = '${doc[nameField] ?? ''}';
        final id = find(name);
        if (id == null) {
          warnings.add(
            'Địa danh "${doc['name']}" (${doc['id']}): không tìm thấy '
            '$label "$name", chưa gắn $field.',
          );
        } else {
          set[field] = id;
          reasons.add('thêm $field');
        }
      }
      if (doc['imageCredits'] is! List) {
        set['imageCredits'] = <Map<String, dynamic>>[];
        reasons.add('thêm imageCredits');
      }
      stamp(doc, set, reasons, now);
      add(PlaceProvider.placesPath, doc, set, const [], reasons);
    }

    for (final doc in docs(PlaceProvider.reviewsPath)) {
      final set = <String, dynamic>{};
      final reasons = <String>[];
      stamp(doc, set, reasons, now);
      add(PlaceProvider.reviewsPath, doc, set, const [], reasons);
    }

    final postDates = <String, DateTime>{};
    for (final doc in docs(PostProvider.postsPath)) {
      final set = <String, dynamic>{};
      final remove = <String>[];
      final reasons = <String>[];
      final status = PostStatus.parse(doc['status']).name;
      if (doc['status'] != status) {
        set['status'] = status;
        reasons.add('đổi status sang mã');
      }
      likes(doc, set, reasons);
      if (doc['bookmarkedBy'] is! List) {
        set['bookmarkedBy'] = <String>[];
        reasons.add('thêm bookmarkedBy');
      }
      final fromDate = parseVietnameseDate(doc['date'] as String?);
      stamp(doc, set, reasons, fromDate ?? now);
      if (doc.containsKey('date')) {
        remove.add('date');
        reasons.add('xoá date');
      }
      postDates['${doc['id']}'] =
          readDate(doc['createdAt']) ?? fromDate ?? now;
      add(PostProvider.postsPath, doc, set, remove, reasons);
    }

    for (final doc in docs(CommentProvider.commentsPath)) {
      final set = <String, dynamic>{};
      final remove = <String>[];
      final reasons = <String>[];
      likes(doc, set, reasons);
      // Bình luận cũ kiểu "2 giờ trước" không suy ra được ngày: lấy ngày của
      // bài viết để bình luận vẫn nằm sau bài.
      final fallback = parseVietnameseDate(doc['date'] as String?) ??
          postDates['${doc['postId']}'] ??
          now;
      stamp(doc, set, reasons, fallback);
      if (doc.containsKey('date')) {
        remove.add('date');
        reasons.add('xoá date');
      }
      add(CommentProvider.commentsPath, doc, set, remove, reasons);
    }

    return MigrationPlan(changes, warnings);
  }
}
