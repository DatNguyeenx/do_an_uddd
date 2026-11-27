import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/account.dart';
import '../services/remote_store.dart';
import 'account_provider.dart';

/// Tài khoản thật: Firebase Authentication (email/mật khẩu) + hồ sơ, vai trò,
/// trạng thái khoá ở Firestore `users/{uid}`.
class FirebaseAccountProvider extends AccountProvider {
  FirebaseAccountProvider({required this._auth, required this._store})
      : super(accounts: const []) {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  static const usersPath = 'users';

  final FirebaseAuth _auth;
  final RemoteStore _store;
  final _ready = Completer<void>();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<Map<String, dynamic>?>? _profileSub;
  StreamSubscription<List<Map<String, dynamic>>>? _allSub;

  Account? _current;
  List<Account> _all = const [];
  bool _signingIn = false;

  @override
  Future<void> get ready => _ready.future;

  @override
  bool get canChangeEmail => false;

  @override
  Account? get current => _current;

  /// Danh sách tài khoản: chỉ admin mới tải (Security Rules chặn người khác).
  @override
  List<Account> get accounts => _all;

  Future<void> _onAuthChanged(User? user) async {
    await _profileSub?.cancel();
    if (user == null) {
      _setCurrent(null);
    } else {
      _profileSub = _store.watchDoc(usersPath, user.uid).listen((data) {
        final account = data == null ? null : Account.fromMap(data);
        // Bị admin khoá khi đang dùng app thì đăng xuất ngay. Đang đăng nhập
        // thì để signIn tự xử lý, nếu không lần đọc hồ sơ của signIn sẽ bị
        // Rules từ chối và báo sai lỗi.
        if (account != null && account.isLocked) {
          if (!_signingIn) signOut();
          return;
        }
        _setCurrent(account);
      }, onError: (_) => _setCurrent(null));
    }
    if (!_ready.isCompleted) {
      // Chờ hồ sơ đầu tiên (nếu có) trước khi báo sẵn sàng.
      if (user != null) {
        await _store.getDoc(usersPath, user.uid).catchError((_) => null);
      }
      if (!_ready.isCompleted) _ready.complete();
    }
  }

  void _setCurrent(Account? account) {
    final wasAdmin = _current?.isAdmin ?? false;
    _current = account;
    final isAdminNow = account?.isAdmin ?? false;
    if (isAdminNow && !wasAdmin) {
      _allSub = _store.watchCollection(usersPath).listen((docs) {
        _all = docs.map(Account.fromMap).toList()
          ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
        notifyListeners();
      }, onError: (_) {});
    } else if (!isAdminNow && wasAdmin) {
      _allSub?.cancel();
      _allSub = null;
      _all = const [];
    }
    notifyListeners();
  }

  @override
  Future<SignInResult> signIn(String email, String password) async {
    _signingIn = true;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      var data = await _store.getDoc(usersPath, user.uid);
      if (data == null) {
        // Tài khoản tạo từ Firebase Console chưa có hồ sơ: tạo hồ sơ thành viên.
        final account = Account(
          id: user.uid,
          name: user.displayName ?? user.email?.split('@').first ?? '',
          email: user.email ?? email.trim(),
          password: '',
          joinedAt: DateTime.now(),
        );
        await _store.set(usersPath, user.uid, account.toMap());
        data = {...account.toMap(), 'id': user.uid};
      }
      final account = Account.fromMap(data);
      if (account.isLocked) {
        await _auth.signOut();
        return SignInResult.locked;
      }
      _setCurrent(account);
      return SignInResult.success;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email' =>
          SignInResult.wrongCredentials,
        'user-disabled' => SignInResult.locked,
        'too-many-requests' => SignInResult.tooManyRequests,
        'network-request-failed' => SignInResult.network,
        _ => SignInResult.error,
      };
    } catch (_) {
      return SignInResult.error;
    } finally {
      _signingIn = false;
    }
  }

  @override
  Future<RegisterResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      final account = Account(
        id: user.uid,
        name: name.trim(),
        email: email.trim(),
        password: '',
        joinedAt: DateTime.now(),
      );
      await _store.set(usersPath, user.uid, account.toMap());
      _setCurrent(account);
      return RegisterResult.success;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'email-already-in-use' => RegisterResult.emailInUse,
        'weak-password' => RegisterResult.weakPassword,
        'invalid-email' => RegisterResult.invalidEmail,
        'network-request-failed' => RegisterResult.network,
        _ => RegisterResult.error,
      };
    } catch (_) {
      return RegisterResult.error;
    }
  }

  @override
  Future<void> signOut() async {
    await _profileSub?.cancel();
    _profileSub = null;
    await _auth.signOut();
    _setCurrent(null);
  }

  @override
  Future<ResetResult> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return ResetResult.sent;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'invalid-email' => ResetResult.invalidEmail,
        'network-request-failed' => ResetResult.network,
        // Firebase không tiết lộ email có tồn tại hay không.
        'user-not-found' => ResetResult.sent,
        _ => ResetResult.error,
      };
    }
  }

  @override
  Future<bool> updateInfo(
    String id, {
    required String name,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    final me = _current;
    if (me == null || me.id != id) return false;
    if (AccountProvider.normalizeEmail(email) !=
        AccountProvider.normalizeEmail(me.email)) {
      return false;
    }
    await _store.update(usersPath, id, {
      'name': name.trim(),
      'phone': phone.trim(),
      'avatarUrl': ?avatarUrl,
    });
    await _auth.currentUser?.updateDisplayName(name.trim());
    _setCurrent(me.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      avatarUrl: avatarUrl,
    ));
    return true;
  }

  @override
  Future<void> setLocked(String id, bool locked) async {
    final target = byId(id);
    if (target == null || target.isAdmin) return;
    await _store.update(usersPath, id, {'status': locked ? 'locked' : 'active'});
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    _allSub?.cancel();
    super.dispose();
  }
}
