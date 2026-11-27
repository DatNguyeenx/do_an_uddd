import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';

enum BannerTone { error, warning }

/// Khung báo lỗi hoặc lưu ý ngay trong màn, kèm nút "Thử lại" tuỳ chọn.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({
    super.key,
    required this.message,
    this.icon,
    this.tone = BannerTone.error,
    this.onRetry,
    this.retryLabel = 'Thử lại',
  });

  final String message;
  final IconData? icon;
  final BannerTone tone;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isError = tone == BannerTone.error;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: isError ? palette.dangerContainer : palette.warningContainer,
          borderRadius: AppRadius.mdAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon ??
                  (isError
                      ? Icons.error_outline_rounded
                      : Icons.info_outline_rounded),
              color: isError ? palette.danger : palette.warning,
            ),
            const Gap(AppSpace.md - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: context.text.bodyMedium),
                  if (onRetry != null) ...[
                    const Gap(AppSpace.sm),
                    AppButton.outlined(
                      label: retryLabel,
                      onPressed: onRetry,
                      small: true,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
