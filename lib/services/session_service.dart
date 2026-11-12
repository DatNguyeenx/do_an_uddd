import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/checkin_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';

/// Thao tác phiên đăng nhập dùng chung cho người dùng và admin.
///
/// Hiện chỉ là phiên demo trong bộ nhớ; khi tích hợp Firebase Auth sẽ gọi
/// thêm `FirebaseAuth.instance.signOut()` tại đây.
class SessionService {
  /// Xoá dữ liệu gắn với phiên (yêu thích, lượt thích/lưu bài, check-in) rồi
  /// quay về màn hình đăng nhập. Hồ sơ, bài đăng và đánh giá đã gửi được giữ.
  static void signOut(BuildContext context) {
    context.read<PlaceProvider>().clearSession();
    context.read<PostProvider>().clearSession();
    context.read<CheckInProvider>().clear();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }
}
