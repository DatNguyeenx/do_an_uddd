import 'package:flutter/material.dart';

import '../../models/place.dart';
import '../../theme/app_theme.dart';

/// Ô tìm địa danh kèm nút lọc tỉnh/thành và danh sách gợi ý khi đang gõ.
class PlaceSearchField extends StatelessWidget {
  const PlaceSearchField({
    super.key,
    required this.controller,
    required this.suggestions,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.onOpenFilter,
    required this.onSuggestionSelected,
  });

  final TextEditingController controller;

  /// Rỗng thì ẩn khung gợi ý.
  final List<Place> suggestions;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onOpenFilter;
  final ValueChanged<Place> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: (_) => onSubmitted(),
          decoration: InputDecoration(
            hintText: 'Tìm địa danh, tỉnh thành…',
            // Chữ to 2 lần thì gợi ý dài hơn một dòng; cho xuống dòng thay vì cắt.
            hintMaxLines: 2,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (controller.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Xóa từ khóa',
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: onClear,
                  ),
                IconButton(
                  tooltip: 'Lọc theo tỉnh/thành',
                  icon: Icon(Icons.tune_rounded, color: palette.textSecondary),
                  onPressed: onOpenFilter,
                ),
              ],
            ),
          ),
        ),
        if (suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.xs),
            child: Card(
              child: Column(
                children: [
                  for (final place in suggestions)
                    ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        place.location,
                        style: context.text.bodySmall!.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      trailing: Icon(
                        Icons.north_west_rounded,
                        size: 16,
                        color: palette.textMuted,
                      ),
                      onTap: () => onSuggestionSelected(place),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
