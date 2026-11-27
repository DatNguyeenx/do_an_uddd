import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

/// Lỗi khi ghi lên Firestore (mất mạng, Security Rules từ chối...). Các
/// provider ghi kiểu "bắn rồi quên" nên báo lỗi vào đây; `WriteErrorListener`
/// hiện SnackBar để người dùng biết thao tác chưa được lưu.
class WriteErrors {
  WriteErrors._();

  static final _controller = StreamController<Object>.broadcast();

  static Stream<Object> get stream => _controller.stream;

  static void report(Object error) => _controller.add(error);

  static String message(Object error) {
    final code = error is FirebaseException ? error.code : '';
    return switch (code) {
      'permission-denied' =>
        'Máy chủ từ chối thao tác này, thay đổi chưa được lưu.',
      'unavailable' || 'network-request-failed' =>
        'Mất kết nối, thay đổi chưa được lưu. Vui lòng thử lại.',
      _ => 'Không lưu được thay đổi. Vui lòng thử lại.',
    };
  }
}
