import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/review.dart';
import '../services/image_upload_service.dart';
import 'app_network_image.dart';
import 'image_picker_field.dart';
import '../theme/app_palette.dart';

/// Chọn tối đa [Review.maxPhotos] ảnh cho đánh giá; mỗi ảnh được tải lên
/// ngay khi chọn, [onChanged] nhận danh sách link đã tải xong.
class ReviewPhotoPicker extends StatefulWidget {
  const ReviewPhotoPicker({
    super.key,
    this.initial = const [],
    required this.onChanged,
    this.onUploadingChanged,
    this.folder = 'reviews',
  });

  final List<String> initial;
  final ValueChanged<List<String>> onChanged;
  final ValueChanged<bool>? onUploadingChanged;
  final String folder;

  @override
  State<ReviewPhotoPicker> createState() => _ReviewPhotoPickerState();
}

class _ReviewPhotoPickerState extends State<ReviewPhotoPicker> {
  static const _size = 76.0;

  late final List<String> _photos = List.of(widget.initial);
  Uint8List? _uploading;
  String? _error;

  bool get _full => _photos.length + (_uploading == null ? 0 : 1) >= Review.maxPhotos;

  Future<void> _add() async {
    final source = await showImageSourceSheet(context);
    if (source == null || !mounted) return;
    final images = context.read<ImageService>();
    setState(() => _error = null);
    try {
      final picked = await images.pick(source);
      if (picked == null || !mounted) return;
      setState(() => _uploading = picked.bytes);
      widget.onUploadingChanged?.call(true);
      final url = await images.uploader.upload(
        picked.bytes,
        fileName: picked.name,
        folder: widget.folder,
      );
      if (!mounted) return;
      setState(() => _photos.add(url));
      widget.onChanged(List.unmodifiable(_photos));
    } on ImageUploadException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Không mở được ảnh, vui lòng thử lại.');
    } finally {
      if (mounted && _uploading != null) {
        setState(() => _uploading = null);
        widget.onUploadingChanged?.call(false);
      }
    }
  }

  void _remove(int index) {
    setState(() => _photos.removeAt(index));
    widget.onChanged(List.unmodifiable(_photos));
  }

  Widget _frame(Widget child) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: _size, height: _size, child: child),
      );

  @override
  Widget build(BuildContext context) {
    final count = _photos.length + (_uploading == null ? 0 : 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ảnh ($count/${Review.maxPhotos})',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _photos.length; i++)
              Stack(
                key: ValueKey('review-photo-$i'),
                children: [
                  _frame(AppNetworkImage(_photos[i])),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Material(
                      color: AppPalette.imageOverlay,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _uploading == null ? () => _remove(i) : null,
                        child: Tooltip(
                          message: 'Bỏ ảnh ${i + 1}',
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.close, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            if (_uploading != null)
              _frame(
                Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      _uploading!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: AppColors.surfaceMuted),
                    ),
                    const ColoredBox(
                      color: AppPalette.imageOverlay,
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                            semanticsLabel: 'Đang tải ảnh lên',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (!_full)
              Tooltip(
                message: 'Thêm ảnh',
                child: _frame(
                  Material(
                    color: AppColors.accent,
                    child: InkWell(
                      onTap: _uploading == null ? _add : null,
                      child: const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (_uploading != null)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Đang tải ảnh lên...',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '$_error Bạn vẫn có thể gửi đánh giá không kèm ảnh.',
              style: const TextStyle(color: AppColors.danger, fontSize: 13),
            ),
          ),
      ],
    );
  }
}

/// Dãy ảnh nhỏ; bấm vào một ảnh để xem toàn màn hình.
class ReviewPhotoStrip extends StatelessWidget {
  const ReviewPhotoStrip(this.photos, {super.key, this.size = 72});

  final List<String> photos;
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < photos.length; i++)
            PhotoThumbnail(
              url: photos[i],
              size: size,
              semanticLabel: 'Ảnh ${i + 1}/${photos.length}',
              onTap: () => openPhotoViewer(context, photos, i),
            ),
        ],
      );
}

class PhotoThumbnail extends StatelessWidget {
  const PhotoThumbnail({
    super.key,
    required this.url,
    required this.onTap,
    this.size,
    this.semanticLabel,
    this.overlay,
  });

  final String url;
  final VoidCallback onTap;
  final double? size;
  final String? semanticLabel;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: semanticLabel,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(url, icon: Icons.image_outlined),
                ?overlay,
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
              ],
            ),
          ),
        ),
      );
}

Future<void> openPhotoViewer(
  BuildContext context,
  List<String> photos,
  int initialIndex,
) =>
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhotoViewerPage(photos: photos, initialIndex: initialIndex),
      ),
    );

/// Xem ảnh toàn màn hình, vuốt ngang để chuyển ảnh, chụm để phóng to.
class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({
    super.key,
    required this.photos,
    this.initialIndex = 0,
  });

  final List<String> photos;
  final int initialIndex;

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  bool _zoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(
            '${_index + 1}/${widget.photos.length}',
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
        body: PageView.builder(
          controller: _controller,
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() {
            _index = i;
            _zoomed = false;
          }),
          itemBuilder: (_, i) => _ZoomablePhoto(
            url: widget.photos[i],
            onZoomChanged: (z) {
              if (z != _zoomed) setState(() => _zoomed = z);
            },
          ),
        ),
      );
}

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({required this.url, required this.onZoomChanged});

  final String url;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
        transformationController: _transform,
        minScale: 1,
        maxScale: 4,
        onInteractionEnd: (_) =>
            widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01),
        child: Center(
          child: AppNetworkImage(
            widget.url,
            fit: BoxFit.contain,
            icon: Icons.broken_image_outlined,
          ),
        ),
      );
}

/// Lưới ảnh của mọi đánh giá đang hiển thị ở một địa danh.
class VisitorPhotosPage extends StatelessWidget {
  const VisitorPhotosPage({super.key, required this.title, required this.photos});

  final String title;
  final List<String> photos;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 160,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: photos.length,
          itemBuilder: (_, i) => PhotoThumbnail(
            url: photos[i],
            semanticLabel: 'Ảnh ${i + 1}/${photos.length}',
            onTap: () => openPhotoViewer(context, photos, i),
          ),
        ),
      );
}
