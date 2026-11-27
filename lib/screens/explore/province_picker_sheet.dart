import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../utils/text_utils.dart';

/// Mở sheet chọn tỉnh/thành. Trả về tên tỉnh, chuỗi rỗng khi chọn "Tất cả",
/// `null` khi đóng sheet mà không chọn.
Future<String?> showProvincePicker(
  BuildContext context, {
  required List<String> provinces,
  required String? selected,
}) => showModalBottomSheet<String>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => _ProvincePicker(provinces: provinces, selected: selected),
);

class _ProvincePicker extends StatefulWidget {
  const _ProvincePicker({required this.provinces, required this.selected});

  final List<String> provinces;
  final String? selected;

  @override
  State<_ProvincePicker> createState() => _ProvincePickerState();
}

class _ProvincePickerState extends State<_ProvincePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = normalizeVietnamese(_query.trim());
    final items = widget.provinces
        .where((p) => q.isEmpty || normalizeVietnamese(p).contains(q))
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .6,
        child: Column(
          children: [
            Text('Lọc theo tỉnh/thành', style: context.text.titleMedium),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.md,
                AppSpace.lg,
                AppSpace.xs,
              ),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Tìm tỉnh/thành',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (q.isEmpty)
                    _option('Tất cả tỉnh/thành', '', widget.selected == null),
                  for (final p in items) _option(p, p, widget.selected == p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(String label, String value, bool selected) => ListTile(
    title: Text(label),
    trailing: selected ? const Icon(Icons.check_rounded) : null,
    onTap: () => Navigator.pop(context, value),
  );
}
