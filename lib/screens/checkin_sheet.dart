import 'package:flutter/material.dart';

import '../config/checkin_config.dart';
import '../models/place.dart';
import '../services/checkin_verifier.dart';
import '../services/geocoding_service.dart';
import '../theme/app_theme.dart';
import '../utils/distance.dart';
import '../widgets/app_button.dart';
import '../widgets/app_network_image.dart';
import '../widgets/error_banner.dart';
import '../widgets/meta_row.dart';

/// Sheet xem địa danh và nhập ghi chú. Bấm xác nhận thì kiểm tra vị trí,
/// đủ gần mới đóng sheet và trả về ghi chú. Tự giữ controller để không bị
/// huỷ khi sheet còn đang chạy hiệu ứng đóng.
class CheckInSheet extends StatefulWidget {
  const CheckInSheet({
    super.key,
    required this.place,
    required this.rating,
    required this.verify,
    required this.openSettings,
  });

  final Place place;
  final double rating;
  final Future<CheckInCheck> Function() verify;

  /// Mở trang bật GPS hoặc trang quyền của app, tuỳ lỗi.
  final Future<void> Function(LocationFailure failure) openSettings;

  @override
  State<CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<CheckInSheet> {
  final _note = TextEditingController();
  bool _checking = false;
  late CheckInCheck? _problem = widget.place.hasCoordinates
      ? null
      : const CheckInNoCoordinates();

  Future<void> _confirm() async {
    setState(() {
      _checking = true;
      _problem = null;
    });
    final check = await widget.verify();
    if (!mounted) return;
    if (check is CheckInAllowed) {
      Navigator.pop(context, _note.text.trim());
      return;
    }
    setState(() {
      _checking = false;
      _problem = check;
    });
  }

  /// Nút trong khung báo lỗi: mở Cài đặt khi người dùng phải tự bật,
  /// còn lại cho thử lấy vị trí lần nữa.
  (String, VoidCallback)? _fixFor(CheckInCheck? problem) => switch (problem) {
    CheckInLocationFailed(failure: LocationFailure.serviceDisabled) => (
      'Bật GPS',
      () => widget.openSettings(LocationFailure.serviceDisabled),
    ),
    CheckInLocationFailed(failure: LocationFailure.deniedForever) => (
      'Mở Cài đặt',
      () => widget.openSettings(LocationFailure.deniedForever),
    ),
    CheckInLocationFailed(failure: LocationFailure.denied) => (
      'Cấp quyền',
      _confirm,
    ),
    CheckInLocationFailed() || CheckInTooFar() => ('Thử lại', _confirm),
    _ => null,
  };

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final place = widget.place;
    final problem = _problem;
    final fix = _fixFor(problem);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpace.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: AppRadius.lgAll,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: AppNetworkImage(place.imageUrl),
                ),
              ),
              const Gap(AppSpace.lg),
              Text(place.name, style: text.headlineSmall),
              const Gap(AppSpace.xs),
              MetaRow(
                icon: Icons.location_on_outlined,
                items: [
                  place.location,
                  place.category,
                  '${widget.rating.toStringAsFixed(1)} sao',
                ],
              ),
              const Gap(AppSpace.md),
              Text(
                place.description,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: text.bodyLarge!.copyWith(color: palette.textSecondary),
              ),
              const Gap(AppSpace.lg),
              TextField(
                controller: _note,
                maxLength: 500,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú hành trình (không bắt buộc)',
                  alignLabelWithHint: true,
                ),
              ),
              const Gap(AppSpace.sm),
              Text(
                'Cần ở trong ${formatDistance(checkInRadiusMeters / 1000)} '
                'quanh địa danh để check-in.',
                style: text.labelSmall!.copyWith(color: palette.textMuted),
              ),
              const Gap(AppSpace.md),
              if (problem?.message case final message?) ...[
                ErrorBanner(
                  message: message,
                  icon: problem is CheckInTooFar
                      ? Icons.wrong_location_outlined
                      : Icons.location_off_outlined,
                  tone: problem is CheckInLocationFailed
                      ? BannerTone.error
                      : BannerTone.warning,
                  onRetry: fix?.$2,
                  retryLabel: fix?.$1 ?? 'Thử lại',
                ),
                const Gap(AppSpace.md),
              ],
              AppButton(
                label: _checking ? 'Đang lấy vị trí…' : 'Xác nhận check-in',
                icon: Icons.add_location_alt_outlined,
                expand: true,
                loading: _checking,
                onPressed: problem is CheckInNoCoordinates ? null : _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
