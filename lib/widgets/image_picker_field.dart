import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../services/image_upload_service.dart';
import '../theme/app_palette.dart';
import 'app_network_image.dart';

/// Hỏi lấy ảnh từ thư viện hay chụp mới.
Future<ImageSource?> showImageSourceSheet(BuildContext context) =>
    showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn từ thư viện'),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Chụp ảnh'),
              onTap: () => Navigator.pop(sheet, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

/// Ô ảnh trong form: xem trước, chọn ảnh từ thư viện/máy ảnh rồi tải lên,
/// xoá ảnh hoặc dán link. Link ảnh nằm trong [controller].
class ImagePickerField extends StatefulWidget {
  const ImagePickerField({
    super.key,
    required this.controller,
    this.folder = '',
    this.label = 'Ảnh',
    this.onUploadingChanged,
  });

  final TextEditingController controller;
  final String folder;
  final String label;
  final ValueChanged<bool>? onUploadingChanged;

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  bool _uploading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _setUploading(bool value) {
    setState(() => _uploading = value);
    widget.onUploadingChanged?.call(value);
  }

  Future<void> _choose() async {
    final source = await showImageSourceSheet(context);
    if (source == null || !mounted) return;

    final images = context.read<ImageService>();
    setState(() => _error = null);
    try {
      final picked = await images.pick(source);
      if (picked == null || !mounted) return;
      _setUploading(true);
      final url = await images.uploader.upload(
        picked.bytes,
        fileName: picked.name,
        folder: widget.folder,
      );
      if (!mounted) return;
      widget.controller.text = url;
    } on ImageUploadException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Không mở được ảnh, vui lòng thử lại.');
    } finally {
      if (mounted && _uploading) _setUploading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.controller.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(url, icon: Icons.add_photo_alternate_outlined),
                if (_uploading)
                  const ColoredBox(
                    color: AppPalette.imageOverlay,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 10),
                          Text(
                            'Đang tải ảnh lên...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _uploading ? null : _choose,
                icon: const Icon(Icons.upload_outlined, size: 18),
                label: Text(url.isEmpty ? 'Chọn ảnh' : 'Đổi ảnh'),
              ),
            ),
            if (url.isNotEmpty) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Xóa ảnh',
                onPressed: _uploading ? null : () => widget.controller.clear(),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          enabled: !_uploading,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: 'Hoặc dán link ảnh',
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.isEmpty) return null;
            final uri = Uri.tryParse(text);
            return uri != null && uri.hasScheme && uri.scheme.startsWith('http')
                ? null
                : 'Link ảnh phải bắt đầu bằng http:// hoặc https://';
          },
        ),
      ],
    );
  }
}
