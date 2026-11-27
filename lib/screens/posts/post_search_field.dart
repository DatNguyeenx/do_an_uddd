import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Ô tìm bài hiện ra khi bấm nút kính lúp trên thanh tiêu đề tab Bài viết.
class PostSearchField extends StatelessWidget {
  const PostSearchField({
    super.key,
    required this.controller,
    required this.hint,
  });

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.lg,
      AppSpace.md,
      AppSpace.lg,
      0,
    ),
    child: ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        autofocus: true,
        textInputAction: TextInputAction.search,
        style: context.text.bodyLarge,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Xoá chữ đã gõ',
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
        ),
      ),
    ),
  );
}
