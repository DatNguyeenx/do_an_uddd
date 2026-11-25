import 'package:flutter/foundation.dart';

import '../data/sample_accounts.dart';

enum SignInResult {
  success,
  wrongCredentials,
  locked,
  tooManyRequests,
  network,
  error,
}

enum RegisterResult { success, emailInUse, weakPassword, invalidEmail, network, error }

enum ResetResult { sent, invalidEmail, unsupported, network, error }

/// Tài khoản và phiên đăng nhập.
///
/// Lớp này là bản demo trong bộ nhớ (dùng cho test và khi không có Firebase);
/// `FirebaseAccountProvider` kế thừa và thay phần bên trong bằng Firebase
/// Auth + Firestore. Các màn hình chỉ dùng API chung ở đây.
class AccountProvider extends ChangeNotifier {
  AccountProvider({List<Account>? accounts})
      : _accounts = List.of(accounts ?? sampleAccounts);

  final List<Account> _accounts;
  String? _currentId;
  int _idSeed = 0;

  /// Hoàn tất khi đã biết phiên đăng nhập cũ (Firebase khôi phục phiên).
  Future<void> get ready => Future.value();

  /// Firebase Auth cần xác minh khi đổi email nên bản Firebase không cho đổi.
  bool get canChangeEmail => true;

  List<Account> get accounts => List.unmodifiable(_accounts);

  /// Tài khoản đang đăng nhập; `null` là khách.
  Account? get current => _currentId == null ? null : byId(_currentId!);
  bool get isGuest => current == null;
  bool get isAdmin => current?.isAdmin ?? false;

  Account? byId(String id) {
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  Account? byEmail(String email) {
    final key = normalizeEmail(email);
    for (final a in accounts) {
      if (normalizeEmail(a.email) == key) return a;
    }
    return null;
  }

  /// Tạo tài khoản thành viên mới và đăng nhập luôn.
  Future<RegisterResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (byEmail(email) != null) return RegisterResult.emailInUse;
    if (password.length < 6) return RegisterResult.weakPassword;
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
    return RegisterResult.success;
  }

  Future<SignInResult> signIn(String email, String password) async {
    final account = byEmail(email);
    if (account == null || account.password != password) {
      return SignInResult.wrongCredentials;
    }
    if (account.isLocked) return SignInResult.locked;
    _currentId = account.id;
    notifyListeners();
    return SignInResult.success;
  }

  Future<void> signOut() async {
    if (_currentId == null) return;
    _currentId = null;
    notifyListeners();
  }

  /// Gửi email đặt lại mật khẩu. Bản demo không gửi được email.
  Future<ResetResult> sendPasswordReset(String email) async =>
      ResetResult.unsupported;

  /// Cập nhật thông tin hồ sơ. Trả về `false` nếu email mới trùng với tài
  /// khoản khác.
  Future<bool> updateInfo(
    String id, {
    required String name,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    final other = byEmail(email);
    if (other != null && other.id != id) return false;
    final index = _accounts.indexWhere((a) => a.id == id);
    if (index == -1) return false;
    _accounts[index] = _accounts[index].copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      avatarUrl: avatarUrl,
    );
    notifyListeners();
    return true;
  }

  /// Khoá / mở khoá tài khoản thành viên. Không khoá được tài khoản admin.
  Future<void> setLocked(String id, bool locked) async {
    final index = _accounts.indexWhere((a) => a.id == id);
    if (index == -1 || _accounts[index].isAdmin) return;
    _accounts[index] = _accounts[index].copyWith(isLocked: locked);
    notifyListeners();
  }
}
