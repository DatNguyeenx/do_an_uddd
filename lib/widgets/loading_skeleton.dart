import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Khối xám nhấp nháy giữ chỗ khi đang tải.
///
/// Hiệu ứng lặp vô hạn nên `pumpAndSettle` trong test sẽ không dừng khi khối
/// này còn trên màn; dùng `pump` hoặc bật `disableAnimations`.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppRadius.smAll,
  });

  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _controller,
    child: Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: context.palette.surfaceMuted,
        borderRadius: widget.borderRadius,
      ),
    ),
  );
}

/// Hình giữ chỗ cho một `PlaceCard` khi danh sách đang tải.
class PlaceCardSkeleton extends StatelessWidget {
  const PlaceCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải',
    child: Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: 16 / 9,
            child: SkeletonBox(borderRadius: BorderRadius.zero),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: box.maxWidth * 0.6, height: 18),
                  const Gap(AppSpace.sm),
                  SkeletonBox(width: box.maxWidth * 0.85, height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
