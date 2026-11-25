import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../provider/account_provider.dart';
import '../provider/admin_provider.dart';
import '../services/session_service.dart';

const _tealSoft = Color(0xFFE6F7F4);

const _donutPalette = [
  AppColors.primary,
  Color(0xFF0284C7),
  Color(0xFFF59E0B),
  Color(0xFF7C3AED),
  Color(0xFFE11D48),
  Color(0xFF10B981),
];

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
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    );

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selected = 0;
  bool collapsed = false;
  String statsScope = 'Tất cả';
  int animSeed = 0;
  int? selectedCategorySlice;
  int? selectedSourceSlice;

  String get page => _sections[selected];

  String get _greetingByTime {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) return 'Chào buổi sáng, Admin 👋';
    if (hour >= 11 && hour < 13) return 'Chào buổi trưa, Admin 👋';
    if (hour >= 13 && hour < 18) return 'Chào buổi chiều, Admin 👋';
    return 'Chào buổi tối, Admin 👋';
  }

  void _replayAnimations() {
    setState(() {
      animSeed++;
      selectedCategorySlice = null;
      selectedSourceSlice = null;
    });
  }

  Future<void> _copyStatsReport(AdminProvider data) async {
    final articles = data.of('Bài viết');
    final community = data.of('Cộng đồng');
    final accounts = data.of('Tài khoản');
    final places = data.of('Địa danh');
    final likes = data.totalLikesByScope(statsScope);
    final cmts = data.totalCommentsByScope(statsScope);
    final cats = data.postCategoryStatsByScope(statsScope);

    final buf = StringBuffer()
      ..writeln('=== BÁO CÁO THỐNG KÊ VIỆT ĐI ($statsScope) ===')
      ..writeln('- Cẩm nang du lịch: ${articles.length} bài')
      ..writeln('- Bài viết cộng đồng: ${community.length} bài')
      ..writeln('- Địa danh du lịch: ${places.length} điểm đến')
      ..writeln('- Tài khoản hệ thống: ${accounts.length} tài khoản')
      ..writeln('- Tương tác ($statsScope): $likes lượt thích · $cmts bình luận')
      ..writeln('- Phân bổ chủ đề:');
    for (final e in cats.entries) {
      buf.writeln('  + ${e.key}: ${e.value}');
    }

    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép báo cáo thống kê vào bộ nhớ tạm'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: narrow ? Drawer(width: 248, child: _sidebar(true)) : null,
      body: Row(
        children: [
          if (!narrow) _sidebar(!collapsed),
          Expanded(
            child: Column(
              children: [
                _topbar(narrow),
                Expanded(
                  child: Consumer<AdminProvider>(
                    builder: (context, data, _) {
                      if (selected == 0) return _overview(data);
                      if (selected == 1) return _statisticsPage(data);
                      return _manager(data, page);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebar(bool expanded) => Container(
        width: expanded ? 248 : 78,
        color: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(expanded ? 22 : 17, 22, 12, 20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.explore, color: AppColors.primary),
                  ),
                  if (expanded) ...[
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Việt Đi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'ADMIN CONSOLE',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (expanded)
              const Padding(
                padding: EdgeInsets.fromLTRB(22, 0, 12, 8),
                child: Text(
                  'MENU',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: List.generate(
                  _sections.length,
                  (i) => _menuItem(i, expanded),
                ),
              ),
            ),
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
                        backgroundColor: AppColors.accent,
                        child: Icon(
                          Icons.person,
                          color: AppColors.primary,
                          size: 18,
                        ),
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
                              context.watch<AccountProvider>().current?.email ??
                                  '',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.more_horiz,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Icon(
                  Icons.person_outline,
                  color: AppColors.textSecondary,
                ),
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
            setState(() {
              selected = i;
              if (i == 0 || i == 1) {
                animSeed++;
                selectedCategorySlice = null;
                selectedSourceSlice = null;
              }
            });
            if (MediaQuery.sizeOf(context).width < 760 &&
                Scaffold.of(context).isDrawerOpen) {
              Navigator.pop(context);
            }
          },
          child: Container(
            height: 42,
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
                Icon(
                  _icons[i],
                  size: 19,
                  color: active ? AppColors.primary : AppColors.textSecondary,
                ),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Text(
                    _sections[i],
                    style: TextStyle(
                      color: active
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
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

  Widget _topbar(bool narrow) => Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            if (narrow)
              Builder(
                builder: (context) => IconButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu),
                ),
              )
            else
              IconButton(
                tooltip: collapsed ? 'Mở rộng menu' : 'Thu gọn menu',
                onPressed: () => setState(() => collapsed = !collapsed),
                icon: const Icon(
                  Icons.menu_open,
                  color: AppColors.textSecondary,
                ),
              ),
            Expanded(
              child: Text(
                switch (selected) {
                  0 => 'Không gian quản trị',
                  1 => 'Thống kê & Phân tích dữ liệu',
                  _ => 'Quản lý $page',
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (selected == 0 || selected == 1)
              IconButton(
                tooltip: 'Chạy lại hiệu ứng biểu đồ',
                onPressed: _replayAnimations,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.primary,
                ),
              ),
            const SizedBox(width: 8),
            const CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.accent,
              child: Icon(Icons.person, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 9),
            if (!narrow)
              const Text(
                'Admin',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
            const SizedBox(width: 6),
            PopupMenuButton<String>(
              tooltip: 'Tài khoản',
              onSelected: (v) {
                if (v == 'logout') SessionService.signOut(context);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'logout', child: Text('Đăng xuất')),
              ],
              child: const Icon(
                Icons.expand_more,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );

  Widget _overview(AdminProvider data) => LayoutBuilder(
        builder: (context, box) {
          final isWide = box.maxWidth > 1050;
          final isTablet = box.maxWidth > 620;
          final cols = isWide ? 4 : (isTablet ? 2 : 1);
          final pad = isTablet ? 28.0 : 16.0;
          final w = box.maxWidth - pad * 2;

          final articles = data.of('Bài viết');
          final community = data.of('Cộng đồng');
          final accounts = data.of('Tài khoản');
          final places = data.of('Địa danh');

          final kpis = [
            (
              'Cẩm nang du lịch',
              articles.length,
              '${articles.where((e) => e.status == 'Đã xuất bản').length} đã xuất bản',
              Icons.article_outlined,
              AppColors.primary,
            ),
            (
              'Bài viết cộng đồng',
              community.length,
              '${community.where((e) => e.status == 'Đang hiển thị').length} đang hiển thị',
              Icons.forum_outlined,
              const Color(0xFF0284C7),
            ),
            (
              'Địa danh du lịch',
              places.length,
              '${data.of('Tỉnh/thành').length} tỉnh/thành phố',
              Icons.place_outlined,
              const Color(0xFF059669),
            ),
            (
              'Tài khoản hệ thống',
              accounts.length,
              '${accounts.where((e) => e.status == 'Hoạt động').length} đang hoạt động',
              Icons.people_outline,
              const Color(0xFF7C3AED),
            ),
          ];

          return ListView(
            padding: EdgeInsets.all(pad),
            children: [
              Text(
                _greetingByTime,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isTablet ? 24 : 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tổng quan nhanh tình hình hoạt động trên Việt Đi.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              if (data.canSeed || data.isSeeding) ...[
                _seedCard(data),
                const SizedBox(height: 20),
              ],
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: cols == 1 ? 2.9 : 1.9,
                children: kpis
                    .map((k) => _animatedKpiCard(k.$1, k.$2, k.$3, k.$4, k.$5))
                    .toList(),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  SizedBox(
                    width: isWide ? (w - 16) * 0.56 : w,
                    child: _topEngagedPostsCard(data, scope: 'Tất cả'),
                  ),
                  SizedBox(
                    width: isWide ? (w - 16) * 0.44 : w,
                    child: _recentPlacesCard(data),
                  ),
                ],
              ),
            ],
          );
        },
      );

  Widget _statisticsPage(AdminProvider data) => LayoutBuilder(
        builder: (context, box) {
          final isWide = box.maxWidth > 1050;
          final isTablet = box.maxWidth > 620;
          final cols = isWide ? 3 : (isTablet ? 2 : 1);
          final pad = isTablet ? 28.0 : 16.0;
          final w = box.maxWidth - pad * 2;

          final articles = data.of('Bài viết');
          final community = data.of('Cộng đồng');
          final accounts = data.of('Tài khoản');
          final places = data.of('Địa danh');
          final reviews = data.of('Đánh giá');

          final publishedArticles =
              articles.where((e) => e.status == 'Đã xuất bản').length;
          final visibleCommunity =
              community.where((e) => e.status == 'Đang hiển thị').length;
          final activeAccounts =
              accounts.where((e) => e.status == 'Hoạt động').length;
          final scopeLikes = data.totalLikesByScope(statsScope);
          final scopeComments = data.totalCommentsByScope(statsScope);
          final totalInteraction = scopeLikes + scopeComments;

          final avgRating = reviews.isEmpty
              ? '0.0'
              : (reviews
                          .map((r) =>
                              double.tryParse(r.values['Điểm'] ?? '0') ?? 0)
                          .reduce((a, b) => a + b) /
                      reviews.length)
                  .toStringAsFixed(1);

          final kpis = [
            (
              'Cẩm nang du lịch',
              articles.length,
              '$publishedArticles đã xuất bản',
              Icons.article_outlined,
              AppColors.primary,
            ),
            (
              'Bài viết cộng đồng',
              community.length,
              '$visibleCommunity đang hiển thị',
              Icons.forum_outlined,
              const Color(0xFF0284C7),
            ),
            (
              'Tương tác ($statsScope)',
              totalInteraction,
              '$scopeLikes thích · $scopeComments bình luận',
              Icons.favorite_border,
              const Color(0xFFE11D48),
            ),
            (
              'Tài khoản hệ thống',
              accounts.length,
              '$activeAccounts đang hoạt động',
              Icons.people_outline,
              const Color(0xFF7C3AED),
            ),
            (
              'Địa danh du lịch',
              places.length,
              '${data.of('Tỉnh/thành').length} tỉnh/thành phố',
              Icons.place_outlined,
              const Color(0xFF059669),
            ),
            (
              'Đánh giá địa điểm',
              reviews.length,
              'Điểm trung bình $avgRating ★',
              Icons.star_outline,
              AppColors.star,
            ),
          ];

          return ListView(
            padding: EdgeInsets.all(pad),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thống kê chuyên sâu Việt Đi',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Chạm vào từng cung màu trên biểu đồ tròn để xem tỷ trọng chi tiết.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: ['Tất cả', 'Cẩm nang', 'Cộng đồng']
                              .map((scope) {
                            final active = statsScope == scope;
                            return GestureDetector(
                              onTap: () => setState(() {
                                statsScope = scope;
                                animSeed++;
                                selectedCategorySlice = null;
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  scope,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        onPressed: () => _copyStatsReport(data),
                        icon: const Icon(Icons.copy_all_rounded, size: 17),
                        label: const Text(
                          'Sao chép báo cáo',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: cols == 1 ? 2.9 : 2.0,
                children: kpis
                    .map((k) => _animatedKpiCard(k.$1, k.$2, k.$3, k.$4, k.$5))
                    .toList(),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  SizedBox(
                    width: isWide ? (w - 16) * 0.56 : w,
                    child: _categoryDonutCard(data),
                  ),
                  SizedBox(
                    width: isWide ? (w - 16) * 0.44 : w,
                    child: _sourceDonutCard(data),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _engagementHealthStrip(data),
              const SizedBox(height: 20),
              _animatedWaveChartCard(data),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  SizedBox(
                    width: isWide ? (w - 16) * 0.56 : w,
                    child: _topEngagedPostsCard(data, scope: statsScope),
                  ),
                  SizedBox(
                    width: isWide ? (w - 16) * 0.44 : w,
                    child: _topAuthorsCard(data),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _contentAndAccountStatusCard(articles, community, accounts),
            ],
          );
        },
      );

  Widget _seedCard(AdminProvider data) => Container(
        padding: const EdgeInsets.all(18),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              color: AppColors.primary,
              size: 32,
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Cơ sở dữ liệu Firebase chưa có địa danh. Nạp 15 địa danh, '
                'tỉnh/thành, loại hình, đánh giá, bài viết và bình luận mẫu?',
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: data.isSeeding
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await data.seedSampleData();
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Đã nạp dữ liệu mẫu')),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Không nạp được dữ liệu: $e'),
                          ),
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
              label: const Text('Nạp dữ liệu mẫu'),
            ),
          ],
        ),
      );

  Widget _animatedKpiCard(
    String label,
    int targetValue,
    String sub,
    IconData icon,
    Color accent,
  ) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  TweenAnimationBuilder<double>(
                    key: ValueKey('kpi-$label-$targetValue-$animSeed'),
                    tween: Tween(begin: 0, end: targetValue.toDouble()),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, val, _) => Text(
                      '${val.round()}',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _categoryDonutCard(AdminProvider data) {
    final stats = data.postCategoryStatsByScope(statsScope);
    final entries = stats.entries.take(6).toList();
    final total = entries.fold(0, (sum, e) => sum + e.value);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đồ thị tròn chủ đề ($statsScope)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Tỷ trọng phần trăm từng thẻ danh mục nội dung',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _tealSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$total lượt gắn thẻ',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  'Chưa có dữ liệu chủ đề trong nhóm này',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            TweenAnimationBuilder<double>(
              key: ValueKey('donut-cat-$statsScope-$total-$animSeed'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) {
                final activeIdx = (selectedCategorySlice != null &&
                        selectedCategorySlice! < entries.length)
                    ? selectedCategorySlice
                    : null;
                final centerTitle = activeIdx != null
                    ? entries[activeIdx].key
                    : 'Tổng thẻ';
                final centerValue = activeIdx != null
                    ? '${((entries[activeIdx].value / total) * 100 * progress).round()}%'
                    : '${(total * progress).round()}';
                final centerSub = activeIdx != null
                    ? '${entries[activeIdx].value} bài viết'
                    : '${entries.length} danh mục';

                return LayoutBuilder(
                  builder: (context, box) {
                    final stackVertical = box.maxWidth < 430;
                    final ring = SizedBox(
                      width: 176,
                      height: 176,
                      child: GestureDetector(
                        onTapDown: (details) {
                          final idx = _hitTestDonut(
                            details.localPosition,
                            const Size(176, 176),
                            entries.map((e) => e.value.toDouble()).toList(),
                          );
                          setState(() {
                            selectedCategorySlice =
                                selectedCategorySlice == idx ? null : idx;
                          });
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(176, 176),
                              painter: _AnimatedDonutChartPainter(
                                values: entries
                                    .map((e) => e.value.toDouble())
                                    .toList(),
                                colors: List.generate(
                                  entries.length,
                                  (i) => _donutPalette[i % _donutPalette.length],
                                ),
                                progress: progress,
                                selectedIndex: activeIdx,
                                strokeWidth: 24,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 28),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    centerTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    centerValue,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    centerSub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    final legend = Column(
                      children: List.generate(entries.length, (i) {
                        final entry = entries[i];
                        final color = _donutPalette[i % _donutPalette.length];
                        final pct = total == 0
                            ? 0
                            : ((entry.value / total) * 100 * progress).round();
                        final countAnim = (entry.value * progress).round();
                        final isSelected = activeIdx == i;

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() {
                            selectedCategorySlice = isSelected ? null : i;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withValues(alpha: 0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$countAnim bài',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 38,
                                  child: Text(
                                    '$pct%',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    );

                    if (stackVertical) {
                      return Column(
                        children: [
                          Center(child: ring),
                          const SizedBox(height: 18),
                          legend,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        ring,
                        const SizedBox(width: 20),
                        Expanded(child: legend),
                      ],
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _sourceDonutCard(AdminProvider data) {
    final sourceStats = data.contentSourceStats;
    final entries = sourceStats.entries.toList();
    final total = entries.fold(0, (sum, e) => sum + e.value);
    const colors = [AppColors.primary, Color(0xFF0284C7)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cơ cấu nguồn bài viết',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'So sánh tỷ lệ giữa Cẩm nang biên tập và Cộng đồng',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          TweenAnimationBuilder<double>(
            key: ValueKey('donut-src-$total-$animSeed'),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              final activeIdx = (selectedSourceSlice != null &&
                      selectedSourceSlice! < entries.length)
                  ? selectedSourceSlice
                  : null;
              final centerLabel = activeIdx != null
                  ? entries[activeIdx].key
                  : 'Tổng bài';
              final centerVal = activeIdx != null && total > 0
                  ? '${((entries[activeIdx].value / total) * 100 * progress).round()}%'
                  : '${(total * progress).round()}';

              return Column(
                children: [
                  SizedBox(
                    width: 156,
                    height: 156,
                    child: GestureDetector(
                      onTapDown: (details) {
                        final idx = _hitTestDonut(
                          details.localPosition,
                          const Size(156, 156),
                          entries.map((e) => e.value.toDouble()).toList(),
                        );
                        setState(() {
                          selectedSourceSlice =
                              selectedSourceSlice == idx ? null : idx;
                        });
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(156, 156),
                            painter: _AnimatedDonutChartPainter(
                              values: entries
                                  .map((e) => e.value.toDouble())
                                  .toList(),
                              colors: colors,
                              progress: progress,
                              selectedIndex: activeIdx,
                              strokeWidth: 22,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                centerLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                centerVal,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: List.generate(entries.length, (i) {
                      final entry = entries[i];
                      final color = colors[i];
                      final pct = total == 0
                          ? 0
                          : ((entry.value / total) * 100 * progress).round();
                      final isSelected = activeIdx == i;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            selectedSourceSlice = isSelected ? null : i;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: EdgeInsets.only(
                              left: i == 0 ? 0 : 6,
                              right: i == 0 ? 6 : 0,
                            ),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withValues(alpha: 0.1)
                                  : AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? color : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      entry.key,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${(entry.value * progress).round()} ($pct%)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  int? _hitTestDonut(Offset pos, Size size, List<double> values) {
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return null;
    final center = Offset(size.width / 2, size.height / 2);
    final dx = pos.dx - center.dx;
    final dy = pos.dy - center.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    final outerR = size.width / 2;
    if (dist < outerR - 36 || dist > outerR + 6) return null;

    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    var current = 0.0;
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * 2 * math.pi;
      if (angle >= current && angle <= current + sweep) return i;
      current += sweep;
    }
    return null;
  }

  Widget _engagementHealthStrip(AdminProvider data) {
    final articles = data.of('Bài viết');
    final community = data.of('Cộng đồng');
    final totalPosts = switch (statsScope) {
      'Cẩm nang' => articles.length,
      'Cộng đồng' => community.length,
      _ => articles.length + community.length,
    };
    final likes = data.totalLikesByScope(statsScope);
    final cmts = data.totalCommentsByScope(statsScope);
    final commentedPosts = data.commentedPostsCountByScope(statsScope);

    final avgEngagement =
        totalPosts == 0 ? 0.0 : (likes + cmts) / totalPosts;
    final discussionPct =
        totalPosts == 0 ? 0 : ((commentedPosts / totalPosts) * 100).round();
    final publishedArticles =
        articles.where((e) => e.status == 'Đã xuất bản').length;
    final publishPct = articles.isEmpty
        ? 0
        : ((publishedArticles / articles.length) * 100).round();

    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth > 760 ? 3 : 1;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: cols,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: cols == 1 ? 4.4 : 2.9,
          children: [
            _healthMetricCard(
              'Tỷ lệ xuất bản cẩm nang',
              publishPct,
              '%',
              '$publishedArticles / ${articles.length} bài đạt chuẩn',
              AppColors.primary,
            ),
            _healthMetricCard(
              'Tỷ lệ bài có thảo luận',
              discussionPct,
              '%',
              '$commentedPosts / $totalPosts bài có bình luận',
              const Color(0xFF0284C7),
            ),
            _healthMetricCard(
              'Tương tác trung bình / bài',
              avgEngagement.round(),
              ' điểm',
              'Trung bình chính xác ${avgEngagement.toStringAsFixed(1)} / bài',
              const Color(0xFF059669),
            ),
          ],
        );
      },
    );
  }

  Widget _healthMetricCard(
    String title,
    int target,
    String suffix,
    String note,
    Color color,
  ) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: _cardDecoration(),
        child: TweenAnimationBuilder<double>(
          key: ValueKey('health-$title-$target-$statsScope-$animSeed'),
          tween: Tween(begin: 0, end: target.toDouble()),
          duration: const Duration(milliseconds: 950),
          curve: Curves.easeOutCubic,
          builder: (context, val, _) => Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: suffix == '%' ? (val / 100).clamp(0.0, 1.0) : 0.75,
                      strokeWidth: 4.5,
                      backgroundColor: AppColors.surfaceMuted,
                      color: color,
                    ),
                    Text(
                      suffix == '%' ? '${val.round()}%' : '${val.round()}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _animatedWaveChartCard(AdminProvider data) {
    final points = data.engagementWaveByScope(statsScope);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Biểu đồ uốn lượn điểm tương tác ($statsScope)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Biến động điểm tương tác (Thích + Bình luận × 2) theo các bài đăng gần nhất',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _tealSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${points.length} mốc dữ liệu',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (points.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  'Chưa có dữ liệu tương tác trong nhóm này',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            TweenAnimationBuilder<double>(
              key: ValueKey('wave-$statsScope-${points.length}-$animSeed'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutQuart,
              builder: (context, progress, _) => Column(
                children: [
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _SmoothWaveChartPainter(
                        points: points,
                        progress: progress,
                        lineColor: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: points
                        .map(
                          (pt) => Text(
                            pt.label,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _topAuthorsCard(AdminProvider data) {
    final authors = data.topAuthorsByScope(statsScope);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tác giả đóng góp nổi bật ($statsScope)',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Xếp hạng theo số lượng bài viết và tổng tương tác nhận được',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          if (authors.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Chưa có dữ liệu tác giả',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            ...List.generate(authors.length, (index) {
              final item = authors[index];
              final initial = item.author.isNotEmpty
                  ? item.author.characters.first.toUpperCase()
                  : '?';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor:
                          index == 0 ? AppColors.accent : AppColors.surfaceMuted,
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: index == 0
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.totalLikes} lượt thích · ${item.totalComments} bình luận',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _tealSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${item.postCount} bài',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _contentAndAccountStatusCard(
    List<AdminRecord> articles,
    List<AdminRecord> community,
    List<AdminRecord> accounts,
  ) {
    final adminCount =
        accounts.where((a) => a.values['Vai trò'] == 'Admin').length;
    final memberCount = accounts.length - adminCount;
    final lockedCount = accounts.where((a) => a.status == 'Đã khóa').length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tình trạng kiểm duyệt nội dung & tài khoản',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Cẩm nang du lịch',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ...['Đã xuất bản', 'Bản nháp', 'Đã ẩn'].map((status) {
            final n = articles.where((e) => e.status == status).length;
            final color = status == 'Đã xuất bản'
                ? AppColors.primary
                : (status == 'Bản nháp'
                    ? AppColors.star
                    : AppColors.textMuted);
            return _animatedProgressRow(status, n, articles.length, color);
          }),
          const Divider(height: 22, color: AppColors.border),
          const Text(
            'Bài đăng cộng đồng',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ...['Đang hiển thị', 'Đã ẩn'].map((status) {
            final n = community.where((e) => e.status == status).length;
            final color = status == 'Đang hiển thị'
                ? const Color(0xFF0284C7)
                : AppColors.danger;
            return _animatedProgressRow(status, n, community.length, color);
          }),
          const Divider(height: 22, color: AppColors.border),
          Row(
            children: [
              Expanded(
                child: _miniBadgeStat(
                  'Thành viên',
                  memberCount,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniBadgeStat(
                  'Quản trị viên',
                  adminCount,
                  const Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniBadgeStat(
                  'Đã khóa',
                  lockedCount,
                  AppColors.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _animatedProgressRow(
    String label,
    int count,
    int total,
    Color color,
  ) {
    final targetRatio = total == 0 ? 0.0 : count / total;
    final targetPct = total == 0 ? 0 : ((count / total) * 100).round();

    return TweenAnimationBuilder<double>(
      key: ValueKey('prog-$label-$count-$total-$animSeed'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        final animPct = (targetPct * t).round();
        return Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    '$count / $total ($animPct%)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: targetRatio * t,
                minHeight: 6,
                backgroundColor: AppColors.surfaceMuted,
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _miniBadgeStat(String label, int targetValue, Color color) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey('badge-$label-$targetValue-$animSeed'),
              tween: Tween(begin: 0, end: targetValue.toDouble()),
              duration: const Duration(milliseconds: 850),
              curve: Curves.easeOutCubic,
              builder: (context, val, _) => Text(
                '${val.round()}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );

  Widget _topEngagedPostsCard(AdminProvider data, {required String scope}) {
    final topPosts = data.topEngagedPostsByScope(scope);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Top bài viết tương tác cao nhất ($scope)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => selected = 5),
                child: const Text(
                  'Xem tất cả',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (topPosts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Chưa có bài viết nào',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
            )
          else
            ...List.generate(topPosts.length, (index) {
              final item = topPosts[index];
              final isCommunity = item.type == 'Cộng đồng';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == 0
                            ? AppColors.accent
                            : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: index == 0
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isCommunity
                                      ? const Color(0xFFE0F2FE)
                                      : _tealSoft,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.type,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isCommunity
                                        ? const Color(0xFF0284C7)
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Tác giả: ${item.author}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          size: 13,
                          color: Color(0xFFE11D48),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${item.likes}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.chat_bubble_outline,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${item.comments}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _recentPlacesCard(AdminProvider data) => Container(
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Địa danh cập nhật gần đây',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...data.of('Địa danh').take(5).map(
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
                            color: AppColors.primary,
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
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${p.values['Đánh giá'] ?? '0.0'} ★',
                          style: const TextStyle(
                            color: Color(0xFFB7791F),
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

  Widget _manager(AdminProvider data, String section) => _ManagerPage(
        key: ValueKey(section),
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
    final result = await showDialog(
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
      SnackBar(
        content: Text(record == null ? 'Đã thêm' : 'Đã cập nhật'),
      ),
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

class _AnimatedDonutChartPainter extends CustomPainter {
  _AnimatedDonutChartPainter({
    required this.values,
    required this.colors,
    required this.progress,
    required this.selectedIndex,
    required this.strokeWidth,
  });

  final List<double> values;
  final List<Color> colors;
  final double progress;
  final int? selectedIndex;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth - 8) / 2;

    final trackPaint = Paint()
      ..color = AppColors.surfaceMuted
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;

    final gap = values.length > 1 ? 0.035 : 0.0;
    var startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sliceAngle = (values[i] / total) * 2 * math.pi * progress;
      final drawSweep = math.max(0.0, sliceAngle - gap * progress);
      if (drawSweep <= 0) {
        startAngle += sliceAngle;
        continue;
      }

      final isSelected = selectedIndex == i;
      final isDimmed = selectedIndex != null && !isSelected;

      final paint = Paint()
        ..color = isDimmed
            ? colors[i % colors.length].withValues(alpha: 0.32)
            : colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? strokeWidth + 5 : strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + (gap * progress) / 2,
        drawSweep,
        false,
        paint,
      );
      startAngle += sliceAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedDonutChartPainter old) =>
      old.progress != progress ||
      old.selectedIndex != selectedIndex ||
      old.values != values;
}

class _SmoothWaveChartPainter extends CustomPainter {
  _SmoothWaveChartPainter({
    required this.points,
    required this.progress,
    required this.lineColor,
  });

  final List<ChartPoint> points;
  final double progress;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const topPad = 24.0;
    const bottomPad = 14.0;
    const sidePad = 14.0;
    final chartW = size.width - sidePad * 2;
    final chartH = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = topPad + (chartH / 3) * i;
      canvas.drawLine(
        Offset(sidePad, y),
        Offset(size.width - sidePad, y),
        gridPaint,
      );
    }

    final maxVal = points
        .map((e) => e.value)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1.0, double.infinity);

    final coords = <Offset>[];
    final stepX = points.length == 1 ? 0.0 : chartW / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : sidePad + stepX * i;
      final normalized = (points[i].value / maxVal) * progress;
      final y = topPad + chartH * (1 - normalized);
      coords.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    if (coords.length == 1) {
      linePath.lineTo(coords.first.dx + 1, coords.first.dy);
    } else {
      for (int i = 0; i < coords.length - 1; i++) {
        final p0 = coords[i];
        final p1 = coords[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }
    }

    final metric = linePath.computeMetrics().firstOrNull;
    final visibleLine = metric == null
        ? linePath
        : metric.extractPath(0, metric.length * progress);

    final areaPath = Path.from(visibleLine);
    final lastVisibleX = coords.isEmpty
        ? sidePad
        : sidePad + (coords.last.dx - sidePad) * progress;
    areaPath.lineTo(lastVisibleX, topPad + chartH);
    areaPath.lineTo(coords.first.dx, topPad + chartH);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.01),
        ],
      ).createShader(Rect.fromLTWH(0, topPad, size.width, chartH));
    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(visibleLine, strokePaint);

    final dotFill = Paint()..color = Colors.white;
    final dotBorder = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < coords.length; i++) {
      final threshold = points.length <= 1 ? 0.0 : i / (points.length - 1);
      if (progress + 0.05 < threshold) continue;
      final pt = coords[i];
      canvas.drawCircle(pt, 4.5, dotFill);
      canvas.drawCircle(pt, 4.5, dotBorder);

      final animScore = (points[i].value * progress).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '$animScore',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pt.dx - tp.width / 2, pt.dy - 18));
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothWaveChartPainter old) =>
      old.progress != progress || old.points != points;
}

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

  void _submit() {
    if (!form.currentState!.validate()) return;
    Navigator.pop(context, {
      for (final e in controllers.entries) e.key: e.value.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final fields = widget.fields;
    final width = fields.length > 3 ? 270.0 : 560.0;
    const optional = ['Vĩ độ', 'Kinh độ', 'Ảnh'];
    const multiline = ['Mô tả', 'Nội dung', 'Mô tả ngắn'];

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
                        widget.record == null
                            ? 'Thêm ${widget.section}'
                            : 'Chỉnh sửa ${widget.section}',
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
                      children: fields.map((field) {
                        final list = widget.choices[field] ?? const <String>[];
                        final decoration = InputDecoration(
                          labelText: field,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        );
                        String? validator(String? v) {
                          final text = v?.trim() ?? '';
                          if (text.isEmpty) {
                            return optional.contains(field)
                                ? null
                                : 'Vui lòng nhập $field';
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

                        if (list.isNotEmpty) {
                          final current = controllers[field]!.text;
                          return SizedBox(
                            width: width,
                            child: DropdownButtonFormField<String>(
                              initialValue:
                                  list.contains(current) ? current : null,
                              decoration: decoration,
                              items: list
                                  .map(
                                    (v) => DropdownMenuItem(
                                      value: v,
                                      child: Text(v),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  controllers[field]!.text = v ?? '',
                              validator: validator,
                            ),
                          );
                        }
                        return SizedBox(
                          width: width,
                          child: TextFormField(
                            controller: controllers[field],
                            maxLines: multiline.contains(field) ? 4 : 1,
                            keyboardType:
                                optional.contains(field) && field != 'Ảnh'
                                    ? const TextInputType.numberWithOptions(
                                        decimal: true,
                                        signed: true,
                                      )
                                    : null,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            decoration: decoration,
                            validator: validator,
                          ),
                        );
                      }).toList(),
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
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: _submit,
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
      builder: (context, box) => ListView(
        padding: EdgeInsets.all(box.maxWidth < 700 ? 16 : 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quản lý ${widget.section.toLowerCase()}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _description(widget.section),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (_canCreate)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: widget.onCreate,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    box.maxWidth < 600
                        ? 'Thêm'
                        : 'Thêm ${widget.section.toLowerCase()}',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration(),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: box.maxWidth > 700 ? 300 : box.maxWidth - 60,
                  height: 42,
                  child: TextField(
                    onChanged: (v) => setState(() => query = v),
                    decoration: InputDecoration(
                      hintText: 'Tìm trong ${widget.section.toLowerCase()}...',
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
                  return SizedBox(
                    width: 190,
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
          else
            _table(context, visible, box.maxWidth),
        ],
      ),
    );
  }

  String _description(String s) => switch (s) {
        'Địa danh' =>
          'Quản lý các điểm đến và thông tin hiển thị trên ứng dụng.',
        'Tỉnh/thành' => 'Danh mục địa phương liên kết với các địa danh.',
        'Loại hình' => 'Phân loại trải nghiệm du lịch.',
        'Bài viết' => 'Quản lý nội dung cẩm nang du lịch.',
        'Đánh giá' => 'Kiểm duyệt phản hồi của cộng đồng.',
        'Cộng đồng' =>
          'Kiểm duyệt bài người dùng đăng: ẩn hoặc xóa bài vi phạm.',
        'Tài khoản' => 'Theo dõi trạng thái tài khoản người dùng.',
        _ => 'Thông tin quản trị nội bộ.',
      };

  Widget _empty() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(50),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.search_off, color: AppColors.textMuted, size: 36),
            SizedBox(height: 10),
            Text(
              'Không tìm thấy dữ liệu phù hợp',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );

  List<String> _columns() => switch (widget.section) {
        'Địa danh' => [
            'Tên',
            'Tỉnh/thành',
            'Loại hình',
            'Đánh giá',
            'Trạng thái',
          ],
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
      color: AppColors.textSecondary,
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
            color: Color(0xFFB7791F),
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
            child: const Icon(
              Icons.landscape_outlined,
              color: AppColors.primary,
              size: 18,
            ),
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
                    color: AppColors.textPrimary,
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
            color: AppColors.textPrimary,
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
        color: good ? const Color(0xFFDCFCE7) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: good ? const Color(0xFF15803D) : const Color(0xFFC2410C),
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
      icon: const Icon(Icons.more_horiz, color: AppColors.textSecondary),
      onSelected: (action) {
        switch (action) {
          case 'edit':
            widget.onEdit(row);
          case 'delete':
            _confirmDelete(context, row);
          case 'toggle':
            _toggle(row);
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
        if (canDelete)
          const PopupMenuItem(value: 'delete', child: Text('Xóa')),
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
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã xóa')),
      );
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