import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/places_data.dart';
import '../provider/account_provider.dart';
import '../provider/admin_provider.dart';
import '../services/admin_stats.dart';
import '../services/session_service.dart';
import '../widgets/image_picker_field.dart';
import 'admin/statistics_tab.dart';
import 'admin/widgets/migration_card.dart';
import '../constants/app_colors.dart';

const _teal = AppColors.primary;
const _ink = AppColors.textPrimary;
const _muted = AppColors.textSecondary;
const _line = AppColors.border;
const _tealSoft = AppColors.accent;
const _tealLight = AppColors.accent;

/// Dưới ngưỡng này (điện thoại) dùng bố cục một cột: danh sách thẻ thay cho
/// bảng, form toàn màn hình.
const _phoneWidth = 600.0;

const _sections = [
  'Tổng quan',
  'Thống kê',
  'Địa danh',
  'Tỉnh/thành',
  'Loại hình',
  'Bài viết',
  'Cộng đồng',
  'Đánh giá',
  'Tài khoản',
];
const _icons = [
  Icons.space_dashboard_outlined,
  Icons.insights_outlined,
  Icons.place_outlined,
  Icons.location_city_outlined,
  Icons.category_outlined,
  Icons.article_outlined,
  Icons.forum_outlined,
  Icons.star_outline,
  Icons.people_outline,
];

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: _line),
);

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int selected = 0;
  bool collapsed = false;

  String get page => _sections[selected];

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: narrow
          ? Drawer(width: 260, child: SafeArea(child: _sidebar(true)))
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (!narrow) _sidebar(!collapsed),
            Expanded(
              child: Column(
                children: [
                  _topbar(narrow),
                  Expanded(
                    child: Consumer<AdminProvider>(
                      builder: (context, data, _) => switch (page) {
                        'Tổng quan' => _overview(data),
                        'Thống kê' => const StatisticsTab(),
                        _ => _manager(data, page),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Sidebar
  Widget _sidebar(bool expanded) => Container(
    width: expanded ? 248 : 78,
    color: Colors.white,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(expanded ? 22 : 17, 22, 12, 26),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _tealLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.explore, color: _teal),
              ),
              if (expanded) ...[
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Việt Đi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      Text(
                        'ADMIN CONSOLE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.2,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (expanded)
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 0, 12, 10),
            child: Text(
              'MENU',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: _muted,
              ),
            ),
          ),
        ...List.generate(_sections.length, (i) => _menuItem(i, expanded)),
        const Spacer(),
        if (expanded)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 17,
                    backgroundColor: _tealLight,
                    child: Icon(Icons.person, color: _teal, size: 18),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.watch<AccountProvider>().current?.name ??
                              'Quản trị viên',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          context.watch<AccountProvider>().current?.email ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.more_horiz, color: _muted),
                ],
              ),
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Icon(Icons.person_outline, color: _muted),
          ),
      ],
    ),
  );

  Widget _menuItem(int i, bool expanded) {
    final active = selected == i;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 9, vertical: 2),
      child: Tooltip(
        message: _sections[i],
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() => selected = i);
            // Màn hình hẹp: chọn xong thì đóng menu.
            if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
              _scaffoldKey.currentState!.closeDrawer();
            }
          },
          child: Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 0),
            decoration: BoxDecoration(
              color: active ? _tealSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(_icons[i], size: 19, color: active ? _teal : _muted),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _sections[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? _teal : AppColors.textSecondary,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Topbar
  Widget _topbar(bool narrow) => Container(
    height: narrow ? 56 : 72,
    padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 24),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: _line)),
    ),
    child: Row(
      children: [
        if (narrow)
          IconButton(
            tooltip: 'Menu quản trị',
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(Icons.menu),
          )
        else
          IconButton(
            tooltip: collapsed ? 'Mở rộng menu' : 'Thu gọn menu',
            onPressed: () => setState(() => collapsed = !collapsed),
            icon: const Icon(Icons.menu_open, color: _muted),
          ),
        Expanded(
          child: Text(
            switch (page) {
              'Tổng quan' => 'Không gian quản trị',
              'Thống kê' => 'Thống kê',
              _ => 'Quản lý $page',
            },
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: narrow ? 16 : 15,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
        if (!narrow) ...[
          const Tooltip(
            message: 'Chưa có thông báo mới',
            child: Icon(Icons.notifications_none, color: _muted),
          ),
          const SizedBox(width: 18),
          const CircleAvatar(
            radius: 17,
            backgroundColor: _tealLight,
            child: Icon(Icons.person, color: _teal, size: 18),
          ),
          const SizedBox(width: 9),
          const Text(
            'Admin',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
          const SizedBox(width: 6),
        ],
        PopupMenuButton<String>(
          tooltip: 'Tài khoản',
          onSelected: (v) {
            if (v == 'logout') SessionService.signOut(context);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'logout', child: Text('Đăng xuất')),
          ],
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: narrow
                ? const CircleAvatar(
                    radius: 16,
                    backgroundColor: _tealLight,
                    child: Icon(Icons.person, color: _teal, size: 18),
                  )
                : const Icon(Icons.expand_more, color: _muted),
          ),
        ),
      ],
    ),
  );

  // Tổng quan
  Widget _overview(AdminProvider data) => LayoutBuilder(
    builder: (context, box) {
      final phone = box.maxWidth < _phoneWidth;
      final cols = box.maxWidth > 1100 ? 4 : 2;
      final pad = phone ? 16.0 : 28.0;
      final w = box.maxWidth - pad * 2;
      final stats = [
        ('Địa danh', data.of('Địa danh').length, Icons.place_outlined),
        (
          'Tỉnh/thành',
          data.of('Tỉnh/thành').length,
          Icons.location_city_outlined,
        ),
        ('Bài viết', data.of('Bài viết').length, Icons.article_outlined),
        ('Tài khoản', data.of('Tài khoản').length, Icons.people_outline),
      ];
      return ListView(
        padding: EdgeInsets.all(pad),
        children: [
          Text(
            '${adminGreeting(DateTime.now())}, Admin 👋',
            style: TextStyle(
              fontSize: phone ? 21 : 25,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Đây là tình hình nội dung trên Việt Đi hôm nay.',
            style: TextStyle(color: _muted),
          ),
          SizedBox(height: phone ? 16 : 24),
          if (data.canSeed || data.isSeeding) ...[
            _seedCard(data, phone),
            const SizedBox(height: 22),
          ],
          const MigrationCard(margin: EdgeInsets.only(bottom: 22)),
          // Chiều cao thẻ theo nội dung để không tràn khi điện thoại phóng to cỡ chữ.
          Wrap(
            spacing: phone ? 10 : 14,
            runSpacing: phone ? 10 : 14,
            children: stats
                .map(
                  (s) => SizedBox(
                    width: ((w - (phone ? 10 : 14) * (cols - 1)) / cols)
                        .floorToDouble(),
                    child: _statCard(s.$1, '${s.$2}', s.$3, compact: phone),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              SizedBox(
                width: w > 900 ? (w - 16) * .57 : w,
                child: _recentCard(data),
              ),
              SizedBox(
                width: w > 900 ? (w - 16) * .43 : w,
                child: _activityCard(data),
              ),
            ],
          ),
        ],
      );
    },
  );

  /// Firestore chưa có hoặc còn thiếu dữ liệu mẫu: cho admin nạp/cập nhật.
  Widget _seedCard(AdminProvider data, bool phone) => Container(
    padding: const EdgeInsets.all(18),
    decoration: _cardDecoration(),
    child: Flex(
      direction: phone ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: phone
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        if (!phone) ...[
          const Icon(Icons.cloud_upload_outlined, color: _teal, size: 32),
          const SizedBox(width: 14),
        ],
        Flexible(
          flex: phone ? 0 : 1,
          fit: phone ? FlexFit.loose : FlexFit.tight,
          child: Text(
            data.isFirstSeed
                ? 'Cơ sở dữ liệu Firebase chưa có địa danh. Nạp '
                      '${samplePlaces.length} địa danh, 34 tỉnh/thành, loại '
                      'hình, đánh giá, bài viết và bình luận mẫu?'
                : 'Có ${data.missingSeedCount} mục dữ liệu mẫu mới hoặc '
                      'còn thiếu ảnh (địa danh, tỉnh/thành theo đơn vị hành '
                      'chính 2025, loại hình). Cập nhật sẽ ghi đè nội dung các địa danh mẫu '
                      'và xoá tỉnh/thành cũ không còn dùng.',
            style: const TextStyle(color: _ink),
          ),
        ),
        const SizedBox(width: 14, height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: _teal),
          onPressed: data.isSeeding
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await data.seedSampleData();
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Đã cập nhật dữ liệu mẫu')),
                    );
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Không nạp được dữ liệu: $e')),
                    );
                  }
                },
          icon: data.isSeeding
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download_outlined, size: 18),
          label: Text(
            data.isFirstSeed ? 'Nạp dữ liệu mẫu' : 'Cập nhật dữ liệu',
          ),
        ),
      ],
    ),
  );

  Widget _statCard(
    String label,
    String value,
    IconData icon, {
    bool compact = false,
  }) => Container(
    padding: EdgeInsets.all(compact ? 14 : 18),
    decoration: _cardDecoration(),
    child: Flex(
      direction: compact ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _tealSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _teal),
        ),
        const SizedBox(width: 13, height: 10),
        compact
            ? _statText(label, value)
            : Expanded(child: _statText(label, value)),
      ],
    ),
  );

  Widget _statText(String label, String value) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: _muted, fontSize: 12),
      ),
      const SizedBox(height: 5),
      Text(
        value,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
    ],
  );

  Widget _recentCard(AdminProvider data) => Container(
    padding: const EdgeInsets.all(20),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Địa danh cập nhật gần đây',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ...data
            .of('Địa danh')
            .take(5)
            .map(
              (p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _tealSoft,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.landscape_outlined,
                        color: _teal,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${p.values['Tỉnh/thành'] ?? '—'} · ${p.values['Loại hình'] ?? '—'}',
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${p.values['Đánh giá'] ?? '0.0'} ★',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    ),
  );

  Widget _activityCard(AdminProvider data) {
    final reviews = data.of('Đánh giá');
    final avg = reviews.isEmpty
        ? '—'
        : (reviews
                      .map((r) => double.tryParse(r.values['Điểm'] ?? '0') ?? 0)
                      .reduce((a, b) => a + b) /
                  reviews.length)
              .toStringAsFixed(1);
    final posts = data.of('Bài viết');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hoạt động cộng đồng',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _metric('Đánh giá', '${reviews.length}')),
              Expanded(child: _metric('Điểm trung bình', avg)),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Phân bố bài viết',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...['Đã xuất bản', 'Bản nháp', 'Đã ẩn'].map((status) {
            final n = posts.where((e) => e.status == status).length;
            final total = posts.length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          status,
                          style: const TextStyle(fontSize: 11, color: _muted),
                        ),
                      ),
                      Text(
                        '$n',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : n / total,
                    minHeight: 5,
                    backgroundColor: _line,
                    color: _teal,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _metric(String title, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: _teal,
        ),
      ),
      Text(title, style: const TextStyle(fontSize: 11, color: _muted)),
    ],
  );

  // Quản lý
  Widget _manager(AdminProvider data, String section) => _ManagerPage(
    key: ValueKey(section), // FIX: reset query/filters khi đổi mục
    section: section,
    data: data,
    onCreate: () => _edit(data, section, null),
    onEdit: (row) => _edit(data, section, row),
  );

  Future<void> _edit(
    AdminProvider data,
    String section,
    AdminRecord? record,
  ) async {
    final fields = _fields(section);
    final choices = {for (final f in fields) f: _choices(section, f, data)};
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _RecordDialog(
        section: section,
        fields: fields,
        choices: choices,
        record: record,
      ),
    );
    if (result == null || !mounted) return;
    data.save(section, record, result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(record == null ? 'Đã thêm' : 'Đã cập nhật')),
    );
  }

  List<String> _fields(String section) => switch (section) {
    'Địa danh' => [
      'Tên',
      'Tỉnh/thành',
      'Loại hình',
      'Địa chỉ',
      'Mô tả',
      'Vĩ độ',
      'Kinh độ',
      'Ảnh',
      'Trạng thái',
    ],
    'Tỉnh/thành' => ['Tên', 'Mô tả'],
    'Loại hình' => ['Tên', 'Mô tả'],
    'Bài viết' => [
      'Tiêu đề',
      'Tác giả',
      'Danh mục',
      'Mô tả ngắn',
      'Nội dung',
      'Ảnh',
      'Ngày cập nhật',
      'Trạng thái',
    ],
    'Đánh giá' => [
      'Người dùng',
      'Địa danh',
      'Điểm',
      'Nội dung',
      'Ngày gửi',
      'Trạng thái',
    ],
    _ => ['Người dùng', 'Email', 'Vai trò', 'Trạng thái', 'Ngày tham gia'],
  };

  List<String> _choices(String section, String field, AdminProvider data) =>
      switch (field) {
        'Tỉnh/thành' => data.of('Tỉnh/thành').map((r) => r.title).toList(),
        'Loại hình' => data.of('Loại hình').map((r) => r.title).toList(),
        'Trạng thái' => switch (section) {
          'Địa danh' => ['Đang hiển thị', 'Đã ẩn'],
          'Bài viết' => ['Đã xuất bản', 'Bản nháp', 'Đã ẩn'],
          'Đánh giá' => ['Đang hiển thị', 'Đã ẩn'],
          _ => ['Hoạt động', 'Đã khóa'],
        },
        'Vai trò' => ['Thành viên', 'Admin'],
        _ => <String>[],
      };
}

//Dialog thêm / sửa
///
class _RecordDialog extends StatefulWidget {
  const _RecordDialog({
    required this.section,
    required this.fields,
    required this.choices,
    required this.record,
  });

  final String section;
  final List<String> fields;
  final Map<String, List<String>> choices;
  final AdminRecord? record;

  @override
  State<_RecordDialog> createState() => _RecordDialogState();
}

class _RecordDialogState extends State<_RecordDialog> {
  final form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> controllers;

  @override
  void initState() {
    super.initState();
    controllers = {
      for (final f in widget.fields)
        f: TextEditingController(
          text: widget.record?.values[f] ?? _defaultFor(f),
        ),
    };
  }

  String _defaultFor(String field) {
    final list = widget.choices[field] ?? const <String>[];
    return field == 'Trạng thái' && list.isNotEmpty ? list.first : '';
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _uploading = false;

  void _submit() {
    if (_uploading || !form.currentState!.validate()) return;
    Navigator.pop(context, {
      for (final e in controllers.entries) e.key: e.value.text.trim(),
    });
  }

  static const _optional = ['Vĩ độ', 'Kinh độ', 'Ảnh'];
  static const _multiline = ['Mô tả', 'Nội dung', 'Mô tả ngắn'];

  String get _title => widget.record == null
      ? 'Thêm ${widget.section}'
      : 'Chỉnh sửa ${widget.section}';

  String? _validate(String field, String? v) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) {
      return _optional.contains(field) ? null : 'Vui lòng nhập $field';
    }
    if (field == 'Vĩ độ' || field == 'Kinh độ') {
      final limit = field == 'Vĩ độ' ? 90 : 180;
      final n = double.tryParse(text);
      if (n == null || n.abs() > limit) {
        return '$field là số từ -$limit đến $limit';
      }
    }
    return null;
  }

  Widget _field(String field) {
    if (field == 'Ảnh') {
      return ImagePickerField(
        controller: controllers[field]!,
        folder: widget.section == 'Bài viết' ? 'posts' : 'places',
        onUploadingChanged: (v) => setState(() => _uploading = v),
      );
    }
    final list = widget.choices[field] ?? const <String>[];
    final decoration = InputDecoration(
      labelText: field,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      isDense: true,
    );
    if (list.isNotEmpty) {
      final current = controllers[field]!.text;
      return DropdownButtonFormField<String>(
        initialValue: list.contains(current) ? current : null,
        isExpanded: true,
        decoration: decoration,
        items: list
            .map(
              (v) => DropdownMenuItem(
                value: v,
                child: Text(v, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (v) => controllers[field]!.text = v ?? '',
        validator: (v) => _validate(field, v),
      );
    }
    return TextFormField(
      controller: controllers[field],
      minLines: _multiline.contains(field) ? 3 : 1,
      maxLines: _multiline.contains(field) ? 6 : 1,
      keyboardType: _optional.contains(field) && field != 'Ảnh'
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : null,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: decoration,
      validator: (v) => _validate(field, v),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fields = widget.fields;
    final phone = MediaQuery.sizeOf(context).width < _phoneWidth;

    // Điện thoại: form toàn màn hình, mỗi ô một hàng, nút Lưu trên thanh tiêu đề.
    if (phone) {
      return Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Đóng',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
            title: Text(_title, overflow: TextOverflow.ellipsis),
            actions: [
              TextButton(
                onPressed: _uploading ? null : _submit,
                child: const Text('Lưu'),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Form(
            key: form,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: fields.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _field(fields[i]),
            ),
          ),
        ),
      );
    }

    final width = fields.length > 3 ? 270.0 : 560.0;
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        for (final field in fields)
                          SizedBox(width: width, child: _field(field)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _teal),
                      onPressed: _uploading ? null : _submit,
                      child: const Text('Lưu thay đổi'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//  Trang quản lý (bảng)
class _ManagerPage extends StatefulWidget {
  const _ManagerPage({
    super.key,
    required this.section,
    required this.data,
    required this.onCreate,
    required this.onEdit,
  });

  final String section;
  final AdminProvider data;
  final VoidCallback onCreate;
  final void Function(AdminRecord row) onEdit;

  @override
  State<_ManagerPage> createState() => _ManagerPageState();
}

class _ManagerPageState extends State<_ManagerPage> {
  String query = '';
  final Map<String, String> filters = {};

  bool get _canCreate =>
      !const ['Cộng đồng', 'Đánh giá', 'Tài khoản'].contains(widget.section);

  @override
  Widget build(BuildContext context) {
    final all = widget.data.of(widget.section);
    final filterFields = switch (widget.section) {
      'Địa danh' => ['Tỉnh/thành', 'Loại hình'],
      'Bài viết' || 'Cộng đồng' || 'Đánh giá' || 'Tài khoản' => ['Trạng thái'],
      _ => const <String>[],
    };
    final visible = all.where((r) {
      final matchText = r.values.values
          .join(' ')
          .toLowerCase()
          .contains(query.toLowerCase());
      final matchFilter = filterFields.every(
        (f) =>
            filters[f] == null ||
            filters[f] == 'Tất cả' ||
            r.values[f] == filters[f],
      );
      return matchText && matchFilter;
    }).toList();

    return LayoutBuilder(
      builder: (context, box) {
        final phone = box.maxWidth < _phoneWidth;
        return ListView(
          padding: EdgeInsets.all(phone ? 16 : 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quản lý ${widget.section.toLowerCase()}',
                        style: TextStyle(
                          fontSize: phone ? 20 : 24,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _description(widget.section),
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (_canCreate && phone) ...[
                  const SizedBox(width: 12),
                  IconButton.filled(
                    tooltip: 'Thêm ${widget.section.toLowerCase()}',
                    style: IconButton.styleFrom(backgroundColor: _teal),
                    onPressed: widget.onCreate,
                    icon: const Icon(Icons.add),
                  ),
                ] else if (_canCreate)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _teal),
                    onPressed: widget.onCreate,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('Thêm ${widget.section.toLowerCase()}'),
                  ),
              ],
            ),
            SizedBox(height: phone ? 14 : 20),
            Container(
              padding: EdgeInsets.all(phone ? 10 : 14),
              decoration: _cardDecoration(),
              child: Wrap(
                spacing: phone ? 8 : 12,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: phone
                        ? double.infinity
                        : (box.maxWidth > 700 ? 300 : box.maxWidth - 60),
                    height: 42,
                    child: TextField(
                      onChanged: (v) => setState(() => query = v),
                      decoration: InputDecoration(
                        hintText:
                            'Tìm trong ${widget.section.toLowerCase()}...',
                        prefixIcon: const Icon(Icons.search, size: 19),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(10),
                      ),
                    ),
                  ),
                  ...filterFields.map((field) {
                    final options = all
                        .map((e) => e.values[field])
                        .whereType<String>()
                        .toSet()
                        .toList();
                    // Điện thoại: các bộ lọc chia đều bề ngang (trừ lề trang
                    // 2x16, đệm khung 2x10, viền 2x1 và khoảng cách giữa ô).
                    final filterWidth = phone
                        ? ((box.maxWidth - 56 - 8 * (filterFields.length - 1)) /
                                  filterFields.length)
                              .floorToDouble()
                        : 190.0;
                    return SizedBox(
                      width: filterWidth,
                      height: 42,
                      child: DropdownButtonFormField<String>(
                        initialValue: filters[field] ?? 'Tất cả',
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: field,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: ['Tất cả', ...options]
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => filters[field] = v ?? 'Tất cả'),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              _empty()
            else if (phone)
              ...visible.map(
                (row) => _RecordCard(
                  section: widget.section,
                  row: row,
                  columns: _columns(),
                  status: _status,
                  actions: (ctx) => _actions(ctx, row),
                  onTap: _canEdit
                      ? () => widget.onEdit(row)
                      : (widget.section == 'Bài viết' ||
                                widget.section == 'Cộng đồng'
                            ? () => _preview(context, row)
                            : null),
                ),
              )
            else
              _table(context, visible, box.maxWidth),
          ],
        );
      },
    );
  }

  bool get _canEdit =>
      !const ['Cộng đồng', 'Đánh giá', 'Tài khoản'].contains(widget.section);

  String _description(String s) => switch (s) {
    'Địa danh' => 'Quản lý các điểm đến và thông tin hiển thị trên ứng dụng.',
    'Tỉnh/thành' => 'Danh mục địa phương liên kết với các địa danh.',
    'Loại hình' => 'Phân loại trải nghiệm du lịch.',
    'Bài viết' => 'Quản lý nội dung cẩm nang du lịch.',
    'Đánh giá' => 'Kiểm duyệt phản hồi của cộng đồng.',
    'Cộng đồng' => 'Kiểm duyệt bài người dùng đăng: ẩn hoặc xóa bài vi phạm.',
    'Tài khoản' => 'Theo dõi trạng thái tài khoản người dùng.',
    _ => 'Thông tin quản trị nội bộ.', // FIX: wildcard đúng cú pháp
  };

  Widget _empty() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(50),
    decoration: _cardDecoration(),
    child: const Column(
      children: [
        Icon(Icons.search_off, color: _muted, size: 36),
        SizedBox(height: 10),
        Text('Không tìm thấy dữ liệu phù hợp', style: TextStyle(color: _muted)),
      ],
    ),
  );

  List<String> _columns() => switch (widget.section) {
    'Địa danh' => ['Tên', 'Tỉnh/thành', 'Loại hình', 'Đánh giá', 'Trạng thái'],
    'Tỉnh/thành' => ['Tên', 'Số địa danh', 'Mô tả'],
    'Loại hình' => ['Tên', 'Số địa danh', 'Mô tả'],
    'Bài viết' => ['Tiêu đề', 'Tác giả', 'Ngày cập nhật', 'Trạng thái'],
    'Cộng đồng' => [
      'Tiêu đề',
      'Tác giả',
      'Ngày đăng',
      'Lượt thích',
      'Bình luận',
      'Trạng thái',
    ],
    'Đánh giá' => [
      'Người dùng',
      'Địa danh',
      'Điểm',
      'Nội dung',
      'Ngày gửi',
      'Trạng thái',
    ],
    _ => ['Người dùng', 'Email', 'Vai trò', 'Trạng thái', 'Ngày tham gia'],
  };

  Widget _table(BuildContext context, List<AdminRecord> rows, double width) {
    final columns = _columns();
    const headStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: _muted,
    );

    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.background),
          columnSpacing: width < 650 ? 20 : 32,
          horizontalMargin: 18,
          columns: [
            ...columns.map((c) => DataColumn(label: Text(c, style: headStyle))),
            const DataColumn(label: Text('Thao tác', style: headStyle)),
          ],
          rows: rows
              .map(
                (r) => DataRow(
                  cells: [
                    ...columns.map((c) => _cell(r, c)),
                    DataCell(_actions(context, r)),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  DataCell _cell(AdminRecord r, String c) {
    final value = r.values[c] ?? '—';

    if (c == 'Trạng thái') return DataCell(_status(value));

    if (c == 'Đánh giá' || c == 'Điểm') {
      return DataCell(
        Text(
          '$value ★',
          style: const TextStyle(
            color: AppColors.warning,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    if (c == 'Tên' && widget.section == 'Địa danh') {
      final url = r.values['Ảnh'] ?? '';
      Widget placeholder() => Container(
        width: 40,
        height: 34,
        color: _tealSoft,
        child: const Icon(Icons.landscape_outlined, color: _teal, size: 18),
      );
      return DataCell(
        SizedBox(
          width: 190,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: url.isEmpty
                    ? placeholder()
                    : Image.network(
                        url,
                        width: 40,
                        height: 34,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => placeholder(),
                      ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final bold = c == 'Tên' || c == 'Tiêu đề' || c == 'Người dùng';
    return DataCell(
      SizedBox(
        width: c == 'Nội dung' ? 230 : (c == 'Tiêu đề' ? 260 : 180),
        child: Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
            color: _ink,
          ),
        ),
      ),
    );
  }

  Widget _status(String value) {
    final good = ['Đang hiển thị', 'Đã xuất bản', 'Hoạt động'].contains(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: good ? AppColors.successContainer : AppColors.warningContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: good ? AppColors.success : AppColors.warning,
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, AdminRecord row) {
    final s = widget.section;
    final canEdit = !const ['Cộng đồng', 'Đánh giá', 'Tài khoản'].contains(s);
    final canDelete = s != 'Tài khoản';
    return PopupMenuButton<String>(
      tooltip: 'Thao tác',
      icon: const Icon(Icons.more_horiz, color: _muted),
      onSelected: (action) {
        switch (action) {
          case 'edit':
            widget.onEdit(row); // FIX: không còn findAncestorStateOfType
          case 'delete':
            _confirmDelete(context, row);
          case 'toggle':
            s == 'Tài khoản' ? _confirmLock(context, row) : _toggle(row);
          case 'preview':
            _preview(context, row);
        }
      },
      itemBuilder: (_) => [
        if (canEdit)
          const PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
        if (s == 'Cộng đồng') ...const [
          PopupMenuItem(value: 'preview', child: Text('Xem nội dung')),
          PopupMenuItem(value: 'toggle', child: Text('Ẩn / hiển thị')),
        ],
        if (s == 'Bài viết') ...const [
          PopupMenuItem(value: 'preview', child: Text('Xem trước')),
          PopupMenuItem(value: 'toggle', child: Text('Xuất bản / ẩn')),
        ],
        if (s == 'Địa danh')
          const PopupMenuItem(value: 'toggle', child: Text('Ẩn / hiển thị')),
        if (s == 'Đánh giá')
          const PopupMenuItem(value: 'toggle', child: Text('Ẩn / khôi phục')),
        if (s == 'Tài khoản' && row.values['Vai trò'] != 'Admin')
          const PopupMenuItem(value: 'toggle', child: Text('Khóa / mở khóa')),
        if (canDelete) const PopupMenuItem(value: 'delete', child: Text('Xóa')),
      ],
    );
  }

  void _toggle(AdminRecord r) {
    final data = widget.data;
    switch (widget.section) {
      case 'Tài khoản':
        data.toggle(r, on: 'Hoạt động', off: 'Đã khóa');
      case 'Bài viết':
        data.toggle(r, on: 'Đã xuất bản', off: 'Đã ẩn');
      default:
        data.toggle(r, on: 'Đang hiển thị', off: 'Đã ẩn');
    }
  }

  Future<void> _confirmLock(BuildContext context, AdminRecord row) async {
    final lock = row.status != AdminProvider.locked;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(lock ? 'Khóa tài khoản?' : 'Mở khóa tài khoản?'),
        content: Text(
          lock
              ? '“${row.title}” sẽ bị đăng xuất và không đăng nhập hay đăng bài được nữa.'
              : '“${row.title}” sẽ dùng lại được ứng dụng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(lock ? 'Khóa' : 'Mở khóa'),
          ),
        ],
      ),
    );
    if (ok == true) _toggle(row);
  }

  Future<void> _confirmDelete(BuildContext context, AdminRecord row) async {
    final messenger = ScaffoldMessenger.of(context);
    if (widget.data.isLinked(widget.section, row)) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Không thể xóa vì vẫn còn địa danh đang liên kết.'),
        ),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Xóa dữ liệu?'),
        content: Text(
          'Bạn có chắc muốn xóa “${row.title}”?${_deleteNote(widget.section)} Thao tác này không hoàn tác được.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok == true) {
      widget.data.remove(widget.section, row);
      messenger.showSnackBar(const SnackBar(content: Text('Đã xóa')));
    }
  }

  String _deleteNote(String section) => switch (section) {
    'Địa danh' => ' Các đánh giá và lượt yêu thích của địa danh cũng bị xóa.',
    'Bài viết' || 'Cộng đồng' => ' Bình luận của bài viết cũng bị xóa.',
    'Đánh giá' => ' Điểm trung bình của địa danh sẽ được tính lại.',
    _ => '',
  };

  void _preview(BuildContext context, AdminRecord r) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(r.title),
      content: SingleChildScrollView(
        child: Text(
          '${r.values['Mô tả ngắn'] ?? ''}\n\n${r.values['Nội dung'] ?? ''}',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Đóng'),
        ),
      ],
    ),
  );
}

/// Một dòng dữ liệu dạng thẻ cho màn hình điện thoại (thay cho bảng).
class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.section,
    required this.row,
    required this.columns,
    required this.status,
    required this.actions,
    this.onTap,
  });

  final String section;
  final AdminRecord row;
  final List<String> columns;
  final Widget Function(String value) status;
  final Widget Function(BuildContext context) actions;
  final VoidCallback? onTap;

  static const _longColumns = ['Nội dung', 'Mô tả'];

  IconData get _icon => switch (section) {
    'Tỉnh/thành' => Icons.location_city_outlined,
    'Loại hình' => Icons.category_outlined,
    'Bài viết' => Icons.article_outlined,
    'Cộng đồng' => Icons.forum_outlined,
    'Đánh giá' => Icons.star_outline,
    'Tài khoản' => Icons.person_outline,
    _ => Icons.landscape_outlined,
  };

  String _format(String column, String value) => switch (column) {
    'Đánh giá' || 'Điểm' => '$value ★',
    'Số địa danh' => '$value địa danh',
    'Lượt thích' => '$value lượt thích',
    'Bình luận' => '$value bình luận',
    _ => value,
  };

  @override
  Widget build(BuildContext context) {
    final details = columns
        .skip(1)
        .where((c) => c != 'Trạng thái' && !_longColumns.contains(c))
        .map((c) => row.values[c] ?? '')
        .where((v) => v.isNotEmpty)
        .toList();
    final formatted = [
      for (final c in columns.skip(1))
        if (c != 'Trạng thái' &&
            !_longColumns.contains(c) &&
            (row.values[c] ?? '').isNotEmpty)
          _format(c, row.values[c]!),
    ];
    final long = columns
        .where(_longColumns.contains)
        .map((c) => row.values[c] ?? '')
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    final hasStatus = columns.contains('Trạng thái');
    final imageUrl = section == 'Địa danh' ? row.values['Ảnh'] ?? '' : '';

    Widget placeholder() => Container(
      width: 52,
      height: 52,
      color: _tealSoft,
      child: Icon(_icon, color: _teal, size: 22),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: imageUrl.isEmpty
                      ? placeholder()
                      : Image.network(
                          imageUrl,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => placeholder(),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.values[columns.first] ?? row.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: _ink,
                        ),
                      ),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          formatted.join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                      if (long.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          long,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (hasStatus) ...[
                        const SizedBox(height: 8),
                        status(row.status),
                      ],
                    ],
                  ),
                ),
                actions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
