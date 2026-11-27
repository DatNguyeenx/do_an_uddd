import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/place.dart';
import '../../models/review.dart';
import '../../provider/place_provider.dart';
import '../../provider/profile_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/review_photos.dart';

/// Mở form đánh giá cho [place]. Truyền [existing] để sửa đánh giá đã gửi.
///
/// Đóng sheet khi chưa gửi thì nội dung đang gõ được giữ lại (trong bộ nhớ,
/// theo địa danh và người dùng) để mở lại không phải gõ từ đầu.
Future<void> showReviewSheet(
  BuildContext context,
  Place place, {
  Review? existing,
}) async {
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReviewForm(place: place, existing: existing),
  );
  if (submitted == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Cảm ơn bạn đã đánh giá!'
                : 'Đã cập nhật đánh giá của bạn',
          ),
        ),
      );
  }
}

class _ReviewDraft {
  const _ReviewDraft(this.stars, this.content, this.photos);

  final int stars;
  final String content;
  final List<String> photos;
}

/// Bản nháp gắn theo PlaceProvider đang chạy (khoá `placeId/uid`): mất khi
/// tắt app, và mỗi lần dựng lại app (như trong test) bắt đầu sạch.
final _draftsByProvider = Expando<Map<String, _ReviewDraft>>();

class _ReviewForm extends StatefulWidget {
  const _ReviewForm({required this.place, this.existing});

  final Place place;
  final Review? existing;

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  static const minLength = 10;
  final _formKey = GlobalKey<FormState>();
  late final String _draftKey;
  late final Map<String, _ReviewDraft> _drafts;
  late final TextEditingController _content;
  late int _stars;
  late List<String> _photos;
  bool _starsError = false;
  bool _uploading = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final places = context.read<PlaceProvider>();
    _drafts = _draftsByProvider[places] ??= {};
    _draftKey =
        '${widget.place.id}/${context.read<ProfileProvider>().userId ?? ''}';
    final draft = _drafts[_draftKey];
    final existing = widget.existing;
    _content = TextEditingController(text: draft?.content ?? existing?.content);
    _stars = draft?.stars ?? existing?.stars ?? 0;
    _photos = draft?.photos ?? existing?.photos ?? const [];
  }

  @override
  void dispose() {
    if (!_submitted) _saveDraft();
    _content.dispose();
    super.dispose();
  }

  void _saveDraft() {
    final existing = widget.existing;
    final unchanged = existing == null
        ? _stars == 0 && _content.text.trim().isEmpty && _photos.isEmpty
        : _stars == existing.stars &&
              _content.text == existing.content &&
              listEquals(_photos, existing.photos);
    if (unchanged) {
      _drafts.remove(_draftKey);
    } else {
      _drafts[_draftKey] = _ReviewDraft(_stars, _content.text, _photos);
    }
  }

  void _submit() {
    final formOk = _formKey.currentState!.validate();
    setState(() => _starsError = _stars == 0);
    if (!formOk || _stars == 0 || _uploading) return;
    final places = context.read<PlaceProvider>();
    final existing = widget.existing;
    if (existing != null) {
      places.updateReview(
        existing.id,
        stars: _stars,
        content: _content.text,
        photos: _photos,
      );
    } else {
      final profile = context.read<ProfileProvider>();
      places.addReview(
        placeId: widget.place.id,
        author: profile.name,
        authorId: profile.userId!,
        stars: _stars,
        content: _content.text,
        photos: _photos,
      );
    }
    _submitted = true;
    _drafts.remove(_draftKey);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpace.lg,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null
                  ? 'Đánh giá ${widget.place.name}'
                  : 'Sửa đánh giá ${widget.place.name}',
              style: text.titleMedium,
            ),
            const Gap(AppSpace.md),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i sao',
                    onPressed: () => setState(() {
                      _stars = i;
                      _starsError = false;
                    }),
                    icon: Icon(
                      i <= _stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: palette.star,
                      size: 36,
                    ),
                  ),
              ],
            ),
            if (_starsError)
              Center(
                child: Text(
                  'Vui lòng chọn số sao',
                  style: text.labelSmall!.copyWith(color: palette.danger),
                ),
              ),
            const Gap(AppSpace.md),
            TextFormField(
              controller: _content,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Nhận xét của bạn',
                hintText: 'Chia sẻ trải nghiệm thực tế tại địa danh này',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v?.trim().length ?? 0) < minLength
                  ? 'Nhận xét cần ít nhất $minLength ký tự'
                  : null,
            ),
            const Gap(AppSpace.xs),
            ReviewPhotoPicker(
              initial: _photos,
              onChanged: (photos) => _photos = photos,
              onUploadingChanged: (v) => setState(() => _uploading = v),
            ),
            const Gap(AppSpace.lg),
            AppButton(
              label: _uploading
                  ? 'Đang tải ảnh lên...'
                  : widget.existing == null
                  ? 'Gửi đánh giá'
                  : 'Lưu thay đổi',
              expand: true,
              onPressed: _uploading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
