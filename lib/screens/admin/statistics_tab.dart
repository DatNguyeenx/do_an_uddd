import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../provider/comment_provider.dart';
import '../../provider/place_provider.dart';
import '../../provider/post_provider.dart';
import '../../services/admin_stats.dart';

const _teal = AppColors.primary;
const _ink = AppColors.textPrimary;
const _muted = AppColors.textSecondary;
const _line = AppColors.border;
const _tealSoft = AppColors.accent;
const _amber = AppColors.star;

const _palette = [
  _teal,
  Color(0xFF2DD4BF),
  _amber,
  Color(0xFF0E7490),
  Color(0xFF94A3B8),
  Color(0xFF99F6E4),
];

BoxDecoration _card() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: _line),
);

/// Tab "Thống kê" của trang quản trị.
class StatisticsTab extends StatefulWidget {
  const StatisticsTab({super.key, this.clock});

  /// Thay giờ hiện tại trong test.
  final DateTime Function()? clock;

  @override
  State<StatisticsTab> createState() => _StatisticsTabState();
}

class _StatisticsTabState extends State<StatisticsTab> {
  StatsScope _scope = StatsScope.all;
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final stats = AdminStats(
      posts: context.watch<PostProvider>().posts,
      comments: context.watch<CommentProvider>().comments,
      places: places.places,
      ratingOf: places.ratingOf,
      reviewCountOf: places.reviewCountOf,
      scope: _scope,
      now: widget.clock?.call(),
    );

    return LayoutBuilder(
      builder: (context, box) {
        final phone = box.maxWidth < 600;
        final pad = phone ? 16.0 : 28.0;
        final w = box.maxWidth - pad * 2;
        final gap = phone ? 10.0 : 16.0;
        final half = w > 900 ? ((w - gap) / 2).floorToDouble() : w;
        return ListView(
          padding: EdgeInsets.all(pad),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Thống kê nội dung',
                  style: TextStyle(
                    fontSize: phone ? 21 : 25,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _teal),
                  onPressed: () => _copyReport(stats),
                  icon: const Icon(Icons.copy_all_outlined, size: 18),
                  label: const Text('Sao chép báo cáo'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in StatsScope.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: _scope == s,
                    selectedColor: _tealSoft,
                    checkmarkColor: _teal,
                    onSelected: (_) => setState(() => _scope = s),
                  ),
              ],
            ),
            SizedBox(height: phone ? 14 : 20),
            _kpis(stats, w, phone),
            SizedBox(height: gap),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                SizedBox(
                  width: half,
                  child: _DonutCard(
                    key: ValueKey('post-share-${_scope.name}'),
                    title: _scope == StatsScope.all
                        ? 'Bài viết theo phân hệ'
                        : 'Bài ${_scope.label.toLowerCase()} theo trạng thái',
                    slices: stats.postShare,
                    unit: 'bài',
                  ),
                ),
                SizedBox(
                  width: half,
                  child: _DonutCard(
                    title: 'Địa danh theo loại hình',
                    slices: stats.placeShare(),
                    unit: 'địa danh',
                  ),
                ),
              ],
            ),
            SizedBox(height: gap),
            _trendCard(stats),
            SizedBox(height: gap),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                SizedBox(
                  width: w > 900 ? ((w - gap * 2) / 3).floorToDouble() : w,
                  child: _RankCard(
                    title: 'Bài nhiều lượt thích',
                    icon: Icons.favorite_border,
                    items: stats.topLikedPosts(),
                    format: (v) => '$v ♥',
                  ),
                ),
                SizedBox(
                  width: w > 900 ? ((w - gap * 2) / 3).floorToDouble() : w,
                  child: _RankCard(
                    title: 'Tác giả nhiều bài',
                    icon: Icons.edit_note,
                    items: stats.topAuthors(),
                    format: (v) => '$v bài',
                  ),
                ),
                SizedBox(
                  width: w > 900 ? ((w - gap * 2) / 3).floorToDouble() : w,
                  child: _RankCard(
                    title: 'Địa danh đánh giá cao',
                    icon: Icons.star_outline,
                    items: stats.topRatedPlaces(),
                    format: (v) => '${(v as double).toStringAsFixed(1)} ★',
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _kpis(AdminStats stats, double w, bool phone) {
    final series = stats.daily(_days);
    final items = [
      ('Bài viết', '${stats.posts.length}', Icons.article_outlined),
      ('Bình luận', '${stats.comments.length}', Icons.chat_bubble_outline),
      ('Lượt thích', '${stats.totalLikes}', Icons.favorite_border),
      (
        'Bài mới $_days ngày',
        '${series.fold(0, (s, d) => s + d.posts)}',
        Icons.trending_up,
      ),
    ];
    final cols = w > 900 ? 4 : 2;
    final gap = phone ? 10.0 : 14.0;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final item in items)
          SizedBox(
            width: ((w - gap * (cols - 1)) / cols).floorToDouble(),
            child: Container(
              padding: EdgeInsets.all(phone ? 12 : 16),
              decoration: _card(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.$3, color: _teal, size: 20),
                  const SizedBox(height: 8),
                  Text(
                    item.$2,
                    key: ValueKey('kpi-${item.$1}'),
                    style: TextStyle(
                      fontSize: phone ? 22 : 26,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  Text(item.$1, style: const TextStyle(color: _muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _trendCard(AdminStats stats) {
    final series = stats.daily(_days);
    final posts = series.fold(0, (s, d) => s + d.posts);
    final comments = series.fold(0, (s, d) => s + d.comments);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Bài viết và bình luận mới',
                style: TextStyle(fontWeight: FontWeight.w700, color: _ink),
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final d in const [7, 30])
                    ChoiceChip(
                      label: Text('$d ngày'),
                      selected: _days == d,
                      selectedColor: _tealSoft,
                      checkmarkColor: _teal,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _days = d),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            label:
                'Biểu đồ $_days ngày: $posts bài viết, $comments bình luận mới',
            child: SizedBox(
              height: 190,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(
                  series,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _legend(_teal, 'Bài viết ($posts)'),
              _legend(_amber, 'Bình luận ($comments)'),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copyReport(AdminStats stats) async {
    await Clipboard.setData(ClipboardData(text: stats.report(days: _days)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã sao chép báo cáo vào bộ nhớ tạm')),
    );
  }
}

Widget _legend(Color color, String label) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
    const SizedBox(width: 6),
    Flexible(
      child: Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
    ),
  ],
);

class _DonutCard extends StatefulWidget {
  const _DonutCard({
    super.key,
    required this.title,
    required this.slices,
    required this.unit,
  });

  final String title;
  final List<StatsSlice> slices;
  final String unit;

  @override
  State<_DonutCard> createState() => _DonutCardState();
}

class _DonutCardState extends State<_DonutCard> {
  int? _selected;

  int get _total => widget.slices.fold(0, (s, x) => s + x.value);

  String _percent(int value) {
    final p = value * 100 / _total;
    return '${p.toStringAsFixed(p == p.roundToDouble() ? 0 : 1)}%';
  }

  void _toggle(int i) => setState(() => _selected = _selected == i ? null : i);

  void _onTap(Offset pos, double size) {
    final center = Offset(size / 2, size / 2);
    final d = pos - center;
    final r = d.distance;
    if (r > size / 2 || r < size / 2 * _DonutPainter.hole) {
      setState(() => _selected = null);
      return;
    }
    // Lát đầu bắt đầu từ 12 giờ, chạy theo chiều kim đồng hồ.
    var angle = math.atan2(d.dy, d.dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;
    var acc = 0.0;
    for (var i = 0; i < widget.slices.length; i++) {
      acc += widget.slices[i].value / _total * math.pi * 2;
      if (angle <= acc) return _toggle(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slices = widget.slices;
    final selected = _selected != null && _selected! < slices.length
        ? _selected
        : null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.w700, color: _ink),
          ),
          const SizedBox(height: 14),
          if (_total == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Chưa có dữ liệu', style: TextStyle(color: _muted)),
              ),
            )
          else ...[
            Center(
              child: LayoutBuilder(
                builder: (context, box) {
                  final size = math.min(box.maxWidth, 180.0);
                  return GestureDetector(
                    key: ValueKey('donut-${widget.title}'),
                    onTapUp: (e) => _onTap(e.localPosition, size),
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: Size.square(size),
                            painter: _DonutPainter(slices, selected),
                          ),
                          SizedBox(
                            width: size * _DonutPainter.hole * 0.8,
                            height: size * _DonutPainter.hole * 0.8,
                            child: FittedBox(child: _center(selected)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < slices.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _toggle(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: selected == i ? _tealSoft : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _legend(
                        _palette[i % _palette.length],
                        '${slices[i].label} · ${slices[i].value}',
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _center(int? selected) {
    final value = selected == null ? _total : widget.slices[selected].value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          selected == null ? '$_total' : _percent(value),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        Text(
          selected == null
              ? widget.unit
              : '${widget.slices[selected].label} ($value)',
          style: const TextStyle(color: _muted),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.selected);

  /// Tỉ lệ bán kính lỗ giữa so với bán kính ngoài.
  static const hole = 0.58;

  final List<StatsSlice> slices;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold(0, (s, x) => s + x.value);
    if (total == 0) return;
    final outer = size.shortestSide / 2;
    final stroke = outer * (1 - hole);
    final center = size.center(Offset.zero);
    var start = -math.pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final sweep = slices[i].value / total * math.pi * 2;
      final active = selected == i;
      final w = active ? stroke : stroke * 0.82;
      final radius = outer - stroke / 2 - (active ? 0 : stroke * 0.09);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = _palette[i % _palette.length].withValues(
          alpha: selected == null || active ? 1 : 0.45,
        );
      // Chừa khe nhỏ giữa các lát khi có nhiều hơn một lát.
      final gapAngle = slices.length > 1 ? 0.025 : 0.0;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start + gapAngle / 2,
        math.max(sweep - gapAngle, 0.001),
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.selected != selected || old.slices != slices;
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.series, {required this.textScaler});

  final List<DailyCount> series;
  final TextScaler textScaler;

  TextPainter _text(String s) => TextPainter(
    text: TextSpan(
      text: s,
      style: const TextStyle(color: _muted, fontSize: 10),
    ),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    final peak = series.fold(
      0,
      (m, d) => math.max(m, math.max(d.posts, d.comments)),
    );
    final top = math.max(4, (peak / 4).ceil() * 4);

    final yLabels = [for (var i = 0; i <= 4; i++) _text('${top * i ~/ 4}')];
    final left = yLabels.last.width + 8;
    final sample = _text('00/00');
    final bottom = size.height - sample.height - 6;
    final chartW = size.width - left - 4;
    final grid = Paint()
      ..color = _line
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = bottom - bottom * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      final t = yLabels[i];
      t.paint(canvas, Offset(left - t.width - 6, y - t.height / 2));
    }

    double x(int i) =>
        left +
        (series.length == 1 ? chartW / 2 : chartW * i / (series.length - 1));
    double y(int v) => bottom - bottom * v / top;

    // Nhãn ngày thưa dần để không chồng nhau khi chọn 30 ngày.
    final step = math.max(
      1,
      (series.length * sample.width * 1.6 / chartW).ceil(),
    );
    for (var i = 0; i < series.length; i += step) {
      final d = series[i].day;
      final t = _text(
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}',
      );
      final cx = (x(i) - t.width / 2).clamp(0.0, size.width - t.width);
      t.paint(canvas, Offset(cx, bottom + 6));
    }

    void line(int Function(DailyCount) pick, Color color) {
      final path = Path();
      for (var i = 0; i < series.length; i++) {
        final p = Offset(x(i), y(pick(series[i])));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
      if (series.length <= 14) {
        final dot = Paint()..color = color;
        for (var i = 0; i < series.length; i++) {
          canvas.drawCircle(Offset(x(i), y(pick(series[i]))), 3.2, dot);
        }
      }
    }

    line((d) => d.comments, _amber);
    line((d) => d.posts, _teal);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.series != series || old.textScaler != textScaler;
}

class _RankCard extends StatelessWidget {
  const _RankCard({
    required this.title,
    required this.icon,
    required this.items,
    required this.format,
  });

  final String title;
  final IconData icon;
  final List<RankedItem> items;
  final String Function(num) format;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _teal, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Chưa có dữ liệu', style: TextStyle(color: _muted)),
            ),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      color: i == 0 ? _teal : _tealSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: FittedBox(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: i == 0 ? Colors.white : _teal,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        if (items[i].detail.isNotEmpty)
                          Text(
                            items[i].detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    format(items[i].value),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _teal,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
