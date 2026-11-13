enum AccountRole {
  member('Thành viên'),
  admin('Admin');

  const AccountRole(this.label);
  final String label;
}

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
    this.role = AccountRole.member,
    this.isLocked = false,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final AccountRole role;
  final bool isLocked;
  final DateTime joinedAt;

  bool get isAdmin => role == AccountRole.admin;

  Account copyWith({
    String? name,
    String? email,
    String? phone,
    bool? isLocked,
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
      );
}
