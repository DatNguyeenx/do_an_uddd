import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/cloudinary_config.dart';

export 'package:image_picker/image_picker.dart' show ImageSource;

class PickedImage {
  const PickedImage(this.bytes, this.name);

  final Uint8List bytes;
  final String name;
}

typedef ImagePickFn = Future<PickedImage?> Function(ImageSource source);

/// Chọn ảnh (thư viện/máy ảnh) và tải ảnh lên. Đăng ký một lần trong
/// `MyApp`; test truyền bản giả.
class ImageService {
  ImageService({ImageUploader? uploader, ImagePickFn? pick})
      : uploader = uploader ?? CloudinaryUploader(),
        pick = pick ?? _pickWithImagePicker;

  final ImageUploader uploader;
  final ImagePickFn pick;

  /// Thu nhỏ ngay trên máy (cạnh dài tối đa 1600px, chất lượng 85%) để tải
  /// lên nhanh.
  static Future<PickedImage?> _pickWithImagePicker(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;
    return PickedImage(await file.readAsBytes(), file.name);
  }
}

class ImageUploadException implements Exception {
  const ImageUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Tải ảnh lên kho lưu trữ và trả về link công khai (https) để lưu vào
/// Firestore. Tách thành lớp trừu tượng để test dùng bản giả.
abstract class ImageUploader {
  /// [folder] là thư mục con, ví dụ `places`, `posts`, `avatars`.
  Future<String> upload(
    Uint8List bytes, {
    required String fileName,
    String folder = '',
  });
}

/// Tải lên Cloudinary qua upload preset kiểu unsigned.
class CloudinaryUploader implements ImageUploader {
  CloudinaryUploader({
    http.Client? client,
    this.cloudName = CloudinaryConfig.cloudName,
    this.uploadPreset = CloudinaryConfig.uploadPreset,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String cloudName;
  final String uploadPreset;

  static const maxBytes = 10 * 1024 * 1024;

  @override
  Future<String> upload(
    Uint8List bytes, {
    required String fileName,
    String folder = '',
  }) async {
    if (cloudName.isEmpty || uploadPreset.isEmpty) {
      throw const ImageUploadException('Chưa cấu hình nơi lưu ảnh (Cloudinary).');
    }
    if (bytes.length > maxBytes) {
      throw const ImageUploadException('Ảnh quá lớn, vui lòng chọn ảnh dưới 10MB.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.https('api.cloudinary.com', '/v1_1/$cloudName/image/upload'),
    )
      ..fields['upload_preset'] = uploadPreset
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
    request.fields['folder'] = folder.isEmpty ? 'viet_di' : 'viet_di/$folder';

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 60)),
      );
    } catch (_) {
      throw const ImageUploadException(
        'Không tải được ảnh lên. Kiểm tra kết nối mạng rồi thử lại.',
      );
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = const {};
    }
    final url = body['secure_url'];
    if (response.statusCode == 200 && url is String && url.isNotEmpty) {
      return optimizedUrl(url);
    }
    final error = (body['error'] as Map?)?['message'];
    throw ImageUploadException(
      'Tải ảnh thất bại (${response.statusCode})'
      '${error == null ? '' : ': $error'}.',
    );
  }

  /// Chèn biến đổi của Cloudinary để ảnh hiển thị nhẹ hơn: tự chọn định
  /// dạng/chất lượng và giới hạn chiều rộng 1600px.
  static String optimizedUrl(String url) {
    const marker = '/image/upload/';
    final i = url.indexOf(marker);
    if (i == -1 || url.contains('${marker}f_auto')) return url;
    final at = i + marker.length;
    return '${url.substring(0, at)}f_auto,q_auto,c_limit,w_1600/${url.substring(at)}';
  }
}
