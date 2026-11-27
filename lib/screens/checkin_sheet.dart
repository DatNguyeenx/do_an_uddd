import 'package:flutter/material.dart';

import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_network_image.dart';
import '../widgets/meta_row.dart';

/// Sheet xem địa danh và nhập ghi chú. Tự giữ controller để không bị huỷ khi
/// sheet còn đang chạy hiệu ứng đóng.
class CheckInSheet extends StatefulWidget {
  const CheckInSheet({super.key, required this.place, required this.rating});

  final Place place;
  final double rating;

  @override
  State<CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<CheckInSheet> {
  final _note = TextEditingController();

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
                'Check-in được ghi nhận thủ công; ứng dụng chưa xác minh GPS.',
                style: text.labelSmall!.copyWith(color: palette.textMuted),
              ),
              const Gap(AppSpace.md),
              AppButton(
                label: 'Xác nhận check-in',
                icon: Icons.add_location_alt_outlined,
                expand: true,
                onPressed: () => Navigator.pop(context, _note.text.trim()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
