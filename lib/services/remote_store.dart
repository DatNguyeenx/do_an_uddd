import 'package:cloud_firestore/cloud_firestore.dart';

/// Lớp lưu trữ từ xa mà các provider ghi xuống. Tách khỏi Firestore để
/// provider không phụ thuộc trực tiếp `cloud_firestore` và test có thể dùng
/// `FakeFirebaseFirestore`.
///
/// Mỗi tài liệu trả về là một `Map` có thêm khoá `id`; mọi `Timestamp` đã
/// được đổi sang `DateTime`.
abstract class RemoteStore {
  Stream<List<Map<String, dynamic>>> watchCollection(String path);
  Stream<Map<String, dynamic>?> watchDoc(String path, String id);
  Future<Map<String, dynamic>?> getDoc(String path, String id);
  Future<void> set(
    String path,
    String id,
    Map<String, dynamic> data, {
    bool merge = false,
  });
  Future<void> update(String path, String id, Map<String, dynamic> data);
  Future<void> delete(String path, String id);

  /// Ghi nhiều tài liệu một lần (tối đa 500 thao tác mỗi lô).
  Future<void> setMany(
    String path,
    Map<String, Map<String, dynamic>> docs, {
    bool merge = false,
  });

  /// Vá nhiều tài liệu đã có: ghi các trường trong `set` (merge) và xoá các
  /// trường trong `remove`. Tài liệu chưa có thì bị bỏ qua chứ không tạo mới.
  Future<void> patchMany(
    String path,
    Map<String, ({Map<String, dynamic> set, List<String> remove})> patches,
  );

  Future<void> addToArray(String path, String id, String field, Object value);
  Future<void> removeFromArray(
    String path,
    String id,
    String field,
    Object value,
  );

  /// Thêm/bỏ [value] khỏi mảng [arrayField] và cộng [delta] vào [counter]
  /// trong cùng một lần ghi (dùng cho lượt thích).
  Future<void> toggleInArray(
    String path,
    String id, {
    required String arrayField,
    required Object value,
    required bool add,
    String? counter,
  });
}

class FirestoreStore implements RemoteStore {
  FirestoreStore([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static Map<String, dynamic> _decode(String id, Map<String, dynamic> data) => {
        for (final e in data.entries) e.key: _convert(e.value),
        'id': id,
      };

  static Object? _convert(Object? value) => switch (value) {
        final Timestamp t => t.toDate(),
        final List l => l.map(_convert).toList(),
        final Map m => {for (final e in m.entries) e.key as String: _convert(e.value)},
        _ => value,
      };

  @override
  Stream<List<Map<String, dynamic>>> watchCollection(String path) =>
      _db.collection(path).snapshots().map(
            (s) => s.docs.map((d) => _decode(d.id, d.data())).toList(),
          );

  @override
  Stream<Map<String, dynamic>?> watchDoc(String path, String id) =>
      _db.collection(path).doc(id).snapshots().map(
            (d) => d.exists ? _decode(d.id, d.data()!) : null,
          );

  @override
  Future<Map<String, dynamic>?> getDoc(String path, String id) async {
    final d = await _db.collection(path).doc(id).get();
    return d.exists ? _decode(d.id, d.data()!) : null;
  }

  @override
  Future<void> set(
    String path,
    String id,
    Map<String, dynamic> data, {
    bool merge = false,
  }) =>
      _db.collection(path).doc(id).set(data, SetOptions(merge: merge));

  @override
  Future<void> update(String path, String id, Map<String, dynamic> data) =>
      _db.collection(path).doc(id).update(data);

  @override
  Future<void> delete(String path, String id) =>
      _db.collection(path).doc(id).delete();

  @override
  Future<void> setMany(
    String path,
    Map<String, Map<String, dynamic>> docs, {
    bool merge = false,
  }) async {
    final entries = docs.entries.toList();
    for (var i = 0; i < entries.length; i += 450) {
      final batch = _db.batch();
      for (final e in entries.skip(i).take(450)) {
        batch.set(
          _db.collection(path).doc(e.key),
          e.value,
          SetOptions(merge: merge),
        );
      }
      await batch.commit();
    }
  }

  @override
  Future<void> patchMany(
    String path,
    Map<String, ({Map<String, dynamic> set, List<String> remove})> patches,
  ) async {
    final entries = patches.entries.toList();
    for (var i = 0; i < entries.length; i += 450) {
      final batch = _db.batch();
      for (final e in entries.skip(i).take(450)) {
        // update (không phải set) để lỡ tài liệu bị xoá giữa chừng thì báo
        // lỗi thay vì tạo ra tài liệu chỉ có vài trường.
        batch.update(_db.collection(path).doc(e.key), {
          ...e.value.set,
          for (final f in e.value.remove) f: FieldValue.delete(),
        });
      }
      await batch.commit();
    }
  }

  @override
  Future<void> addToArray(String path, String id, String field, Object value) =>
      _db.collection(path).doc(id).update({
        field: FieldValue.arrayUnion([value]),
      });

  @override
  Future<void> removeFromArray(
    String path,
    String id,
    String field,
    Object value,
  ) =>
      _db.collection(path).doc(id).update({
        field: FieldValue.arrayRemove([value]),
      });

  @override
  Future<void> toggleInArray(
    String path,
    String id, {
    required String arrayField,
    required Object value,
    required bool add,
    String? counter,
  }) =>
      _db.collection(path).doc(id).update({
        arrayField: add
            ? FieldValue.arrayUnion([value])
            : FieldValue.arrayRemove([value]),
        ?counter: FieldValue.increment(add ? 1 : -1),
      });
}

/// Đọc ngày từ dữ liệu Firestore đã giải mã (DateTime) hoặc chuỗi ISO.
DateTime? readDate(Object? value) => switch (value) {
      final DateTime d => d,
      final String s => DateTime.tryParse(s),
      _ => null,
    };

List<String> readStringList(Object? value) =>
    value is List ? value.map((e) => '$e').toList() : <String>[];
