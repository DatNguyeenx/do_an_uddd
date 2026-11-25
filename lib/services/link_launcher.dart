import 'package:url_launcher/url_launcher.dart';

typedef LaunchFn = Future<bool> Function(Uri uri);

/// Mở link bằng app hoặc trình duyệt bên ngoài. Đăng ký trong `MyApp`;
/// test truyền bản giả.
class LinkLauncher {
  LinkLauncher({LaunchFn? launch}) : _launch = launch ?? _launchExternal;

  final LaunchFn _launch;

  Future<bool> open(Uri uri) async {
    try {
      return await _launch(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _launchExternal(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}
