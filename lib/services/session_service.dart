import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/account_provider.dart';
import '../provider/checkin_provider.dart';
import '../provider/comment_provider.dart';
import '../provider/notification_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';
import '../provider/profile_provider.dart';
import 'remote_store.dart';

/// Phiên đăng nhập dùng chung cho người dùng và admin. Các màn hình chỉ gọi
/// lớp này; bên dưới là [AccountProvider] (demo trong bộ nhớ hoặc Firebase).
class SessionService {
  /// Đang dùng Firebase; `false` là bản demo dữ liệu trong bộ nhớ.
  static bool usesFirebase(BuildContext context) {
    try {
      return context.read<RemoteStore?>() != null;
    } on ProviderNotFoundException {
      return false;
    }
  }

  /// Đăng nhập; thành công thì nạp hồ sơ và chuyển tới trang quản trị (admin)
  /// hoặc trang chủ (thành viên).
  static Future<SignInResult> signIn(
    BuildContext context, {
    required String email,
    required String password,
  }) async {
    final accounts = context.read<AccountProvider>();
    final result = await accounts.signIn(email, password);
    if (result == SignInResult.success && context.mounted) {
      _enterApp(context);
    }
    return result;
  }

  /// Đăng ký thành viên mới và đăng nhập luôn.
  static Future<RegisterResult> register(
    BuildContext context, {
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await context
        .read<AccountProvider>()
        .register(name: name, email: email, password: password);
    if (result == RegisterResult.success && context.mounted) {
      _enterApp(context);
    }
    return result;
  }

  /// Phiên cũ còn hiệu lực (Firebase tự đăng nhập lại) thì vào thẳng app.
  static void resume(BuildContext context) {
    if (context.read<AccountProvider>().isGuest) return;
    _enterApp(context);
  }

  /// Vào app với tư cách khách: chỉ xem, không lưu/đánh giá/đăng bài.
  static Future<void> continueAsGuest(BuildContext context) async {
    final accounts = context.read<AccountProvider>();
    final navigator = Navigator.of(context);
    await accounts.signOut();
    if (!context.mounted) return;
    _bindSession(context);
    navigator.pushNamedAndRemoveUntil('/home', (_) => false);
  }

  static void _enterApp(BuildContext context) {
    _bindSession(context);
    Navigator.of(context).pushNamedAndRemoveUntil(
      context.read<AccountProvider>().isAdmin ? '/admin' : '/home',
      (_) => false,
    );
  }

  /// Nạp hồ sơ và gắn dữ liệu riêng của người dùng (yêu thích, check-in,
  /// lượt thích) vào các provider.
  static void _bindSession(BuildContext context) {
    final account = context.read<AccountProvider>().current;
    final profile = context.read<ProfileProvider>()..loadAccount(account);
    context
        .read<CommentProvider>()
        .setCurrentAuthor(profile.name, authorId: profile.userId);
    context.read<PlaceProvider>().bindUser(profile.userId);
    context.read<PostProvider>().bindUser(profile.userId);
    context.read<CheckInProvider>().bindUser(profile.userId);
    context
        .read<NotificationProvider>()
        .bindUser(profile.userId, name: profile.name);
  }

  /// Đăng xuất: dữ liệu phiên được xoá khỏi máy (bản Firebase vẫn giữ trên
  /// server), trở về khách rồi quay lại màn hình đăng nhập.
  static Future<void> signOut(BuildContext context) async {
    final accounts = context.read<AccountProvider>();
    final navigator = Navigator.of(context);
    context.read<PlaceProvider>().clearSession();
    context.read<PostProvider>().clearSession();
    context.read<CheckInProvider>().clear();
    context.read<NotificationProvider>().clear();
    await accounts.signOut();
    if (!context.mounted) return;
    _bindSession(context);
    navigator.pushNamedAndRemoveUntil('/login', (_) => false);
  }

  /// Trả về `true` nếu đã đăng nhập. Nếu là khách thì hỏi có muốn đăng nhập
  /// không và trả về `false` (thao tác bị huỷ).
  static bool requireLogin(BuildContext context, {String? action}) {
    if (!context.read<ProfileProvider>().isGuest) return true;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.lock_outline),
        title: const Text('Cần đăng nhập'),
        content: Text(
          'Bạn cần đăng nhập để ${action ?? 'dùng chức năng này'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.of(context).pushNamed('/login');
            },
            child: const Text('Đăng nhập'),
          ),
        ],
      ),
    );
    return false;
  }
}
