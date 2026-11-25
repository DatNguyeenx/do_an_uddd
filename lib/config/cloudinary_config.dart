/// Cloudinary dùng để lưu ảnh tải lên từ app (ảnh địa danh, bài viết, ảnh
/// đại diện). Upload preset kiểu *unsigned* nên app không cần API Secret;
/// có thể thay bằng `--dart-define` khi build.
class CloudinaryConfig {
  static const cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'tyy9tokx',
  );
  static const uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'viet_di_unsigned',
  );

  static bool get isConfigured => cloudName.isNotEmpty && uploadPreset.isNotEmpty;
}
