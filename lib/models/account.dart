import '../services/remote_store.dart';

/// Vai trò tài khoản. Firestore lưu [name] (`user`, `admin`); [label] chỉ
/// để hiển thị.
enum AccountRole {
  user('Thành viên'),
  admin('Admin');

  const AccountRole(this.label);
  final String label;

  /// Nhận cả mã lẫn nhãn cũ. Giá trị lạ coi là thành viên thường để không
  /// cấp nhầm quyền admin.
  static AccountRole parse(Object? value) =>
      value == 'admin' || value == admin.label ? admin : user;
}

/// Trạng thái `active`/`locked` của tài khoản, đọc được cả nhãn cũ.
bool isLockedStatus(Object? value) =>
    value == 'locked' || value == 'Đã khoá' || value == 'Đã khóa';

/// Tài khoản demo lưu trong bộ nhớ. Mật khẩu để dạng chữ thường vì chỉ phục
/// vụ demo; khi chuyển sang Firebase Auth sẽ bỏ trường này.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.joinedAt,
    this.phone = '',
    this.role = AccountRole.user,
    this.isLocked = false,
    this.avatarUrl = '',
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final AccountRole role;
  final bool isLocked;
  final DateTime joinedAt;

  /// Link ảnh đại diện, rỗng nếu chưa có.
  final String avatarUrl;

  bool get isAdmin => role == AccountRole.admin;

  Account copyWith({
    String? name,
    String? email,
    String? phone,
    bool? isLocked,
    String? avatarUrl,
  }) =>
      Account(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        password: password,
        phone: phone ?? this.phone,
        role: role,
        isLocked: isLocked ?? this.isLocked,
        joinedAt: joinedAt,
        avatarUrl: avatarUrl ?? this.avatarUrl,
      );

  /// Hồ sơ lưu ở `users/{uid}` (không lưu mật khẩu).
  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'status': isLocked ? 'locked' : 'active',
        'joinedAt': joinedAt,
        'avatarUrl': avatarUrl,
      };

  static Account fromMap(Map<String, dynamic> m) => Account(
        id: '${m['id']}',
        name: '${m['name'] ?? ''}',
        email: '${m['email'] ?? ''}',
        password: '',
        phone: '${m['phone'] ?? ''}',
        role: AccountRole.parse(m['role']),
        isLocked: isLockedStatus(m['status']),
        joinedAt: readDate(m['joinedAt']) ??
            readDate(m['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        avatarUrl: '${m['avatarUrl'] ?? ''}',
      );
}
