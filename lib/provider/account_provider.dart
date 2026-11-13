import 'package:flutter/foundation.dart';

import '../data/sample_accounts.dart';

enum SignInResult { success, wrongCredentials, locked }

/// Tài khoản và phiên đăng nhập demo, chỉ lưu trong bộ nhớ.
///
/// Đây là lớp sẽ thay bằng Firebase Auth + collection `users` khi tích hợp;
/// các màn hình chỉ gọi [register], [signIn], [signOut], [current].
class AccountProvider extends ChangeNotifier {
  AccountProvider({List<Account>? accounts})
      : _accounts = List.of(accounts ?? sampleAccounts);

  final List<Account> _accounts;
  String? _currentId;
  int _idSeed = 0;

  List<Account> get accounts => List.unmodifiable(_accounts);

  /// Tài khoản đang đăng nhập; `null` là khách.
  Account? get current => _currentId == null ? null : byId(_currentId!);
  bool get isGuest => current == null;
  bool get isAdmin => current?.isAdmin ?? false;

  Account? byId(String id) {
    for (final a in _accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  static String _normalize(String email) => email.trim().toLowerCase();

  Account? byEmail(String email) {
    final key = _normalize(email);
    for (final a in _accounts) {
      if (_normalize(a.email) == key) return a;
    }
    return null;
  }

  /// Tạo tài khoản thành viên mới và đăng nhập luôn. Trả về `null` nếu email
  /// đã được dùng.
  Account? register({
    required String name,
    required String email,
    required String password,
  }) {
    if (byEmail(email) != null) return null;
    final account = Account(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}-${_idSeed++}',
      name: name.trim(),
      email: email.trim(),
      password: password,
      joinedAt: DateTime.now(),
    );
    _accounts.add(account);
    _currentId = account.id;
    notifyListeners();
    return account;
  }

  SignInResult signIn(String email, String password) {
    final account = byEmail(email);
    if (account == null || account.password != password) {
      return SignInResult.wrongCredentials;
    }
    if (account.isLocked) return SignInResult.locked;
    _currentId = account.id;
    notifyListeners();
    return SignInResult.success;
  }

  void signOut() {
    if (_currentId == null) return;
    _currentId = null;
    notifyListeners();
  }

  /// Cập nhật thông tin hồ sơ. Trả về `false` nếu email mới trùng với tài
  /// khoản khác.
  bool updateInfo(
    String id, {
    required String name,
    required String email,
    required String phone,
  }) {
    final other = byEmail(email);
    if (other != null && other.id != id) return false;
    final index = _accounts.indexWhere((a) => a.id == id);
    if (index == -1) return false;
    _accounts[index] = _accounts[index].copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );
    notifyListeners();
    return true;
  }

  /// Khoá / mở khoá tài khoản thành viên. Không khoá được tài khoản admin.
  void setLocked(String id, bool locked) {
    final index = _accounts.indexWhere((a) => a.id == id);
    if (index == -1 || _accounts[index].isAdmin) return;
    _accounts[index] = _accounts[index].copyWith(isLocked: locked);
    notifyListeners();
  }
}
