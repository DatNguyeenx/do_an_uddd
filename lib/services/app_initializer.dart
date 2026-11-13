import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Khởi tạo Firebase. Cấu hình hiện chỉ có cho Android; nền tảng khác (web,
/// desktop, test) chạy bằng dữ liệu demo trong bộ nhớ.
class AppInitializer {
  /// Trả về `true` nếu Firebase sẵn sàng.
  static Future<bool> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      debugPrint('Firebase chưa được cấu hình cho nền tảng này.');
      return false;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      return true;
    } catch (e) {
      debugPrint('Không khởi tạo được Firebase: $e');
      return false;
    }
  }
}
