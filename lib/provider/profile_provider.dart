import 'package:flutter/foundation.dart';

import '../models/account.dart';

/// Hồ sơ của người đang dùng app, nạp từ tài khoản khi đăng nhập
/// (xem `SessionService`). Khi chưa đăng nhập ([isGuest]) [userId] là `null`.
class ProfileProvider extends ChangeNotifier {
  static const guestName = 'Khách';

  String? userId;
  String name = guestName;
  String username = '';
  String email = '';
  String phone = '';
  String? avatarUrl;

  bool get isGuest => userId == null;

  /// Nạp hồ sơ từ [account]; truyền `null` để trở về trạng thái khách.
  void loadAccount(Account? account) {
    userId = account?.id;
    name = account?.name ?? guestName;
    email = account?.email ?? '';
    phone = account?.phone ?? '';
    username = account == null ? '' : usernameFromEmail(account.email);
    final avatar = account?.avatarUrl ?? '';
    avatarUrl = avatar.isEmpty ? null : avatar;
    notifyListeners();
  }

  /// Tên tài khoản gợi ý từ email: bỏ ký tự không hợp lệ (vd: '+'), tối đa
  /// 20 ký tự.
  static String usernameFromEmail(String email) {
    final local = email.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9_.]'), '_');
    return local.length > 20 ? local.substring(0, 20) : local;
  }

  void update({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String? avatarUrl,
  }) {
    this.name = name;
    this.username = username;
    this.email = email;
    this.phone = phone;
    this.avatarUrl = avatarUrl;
    notifyListeners();
  }
}
