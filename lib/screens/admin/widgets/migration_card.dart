import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../constants/app_colors.dart';
import '../../../services/migration_service.dart';
import '../../../services/remote_store.dart';

/// Xuất file sao lưu. Tách ra để test thay bằng hàm giả.
typedef BackupExporter = Future<bool> Function(String fileName, String json);

Future<bool> shareBackupFile(String fileName, String json) async {
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(json)),
          mimeType: 'application/json',
        ),
      ],
      fileNameOverrides: [fileName],
      subject: fileName,
    ),
  );
  return result.status != ShareResultStatus.dismissed;
}

/// Thẻ "Chuyển dữ liệu sang lược đồ v2" ở trang tổng quan admin.
///
/// Quét → xem trước → sao lưu JSON → ghi. Nút ghi chỉ bật sau khi sao lưu.
/// Không có Firestore (bản demo) thì không hiện.
class MigrationCard extends StatefulWidget {
  const MigrationCard({
    super.key,
    this.store,
    this.exportBackup,
    this.margin = EdgeInsets.zero,
  });

  /// Mặc định lấy `RemoteStore?` từ Provider.
  final RemoteStore? store;
  final BackupExporter? exportBackup;

  /// Khoảng cách ngoài thẻ; không tính khi thẻ ẩn.
  final EdgeInsets margin;

  @override
  State<MigrationCard> createState() => _MigrationCardState();
}

enum _Step { idle, scanning, preview, writing, done }

class _MigrationCardState extends State<MigrationCard> {
  _Step _step = _Step.idle;
  MigrationPlan? _plan;
  bool _backedUp = false;
  int _written = 0;
  String? _error;

  RemoteStore? get _store {
    if (widget.store != null) return widget.store;
    try {
      return context.read<RemoteStore?>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _scan() async {
    final store = _store;
    if (store == null) return;
    setState(() {
      _step = _Step.scanning;
      _error = null;
      _backedUp = false;
    });
    try {
      final plan = await MigrationService(store).scan();
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _step = _Step.preview;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Không quét được: $e';
        _step = _Step.idle;
      });
    }
  }

  String get _fileName {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'vietdi-sao-luu-${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}.json';
  }

  Future<void> _backup({bool copy = false}) async {
    final plan = _plan;
    if (plan == null) return;
    final json = plan.backupJson();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = copy
          ? await Clipboard.setData(ClipboardData(text: json))
              .then((_) => true)
          : await (widget.exportBackup ?? shareBackupFile)(_fileName, json);
      if (!mounted) return;
      setState(() => _backedUp = _backedUp || ok);
      messenger.showSnackBar(SnackBar(
        content: Text(ok
            ? (copy
                ? 'Đã chép bản sao lưu vào bộ nhớ tạm'
                : 'Đã xuất file $_fileName')
            : 'Chưa lưu bản sao lưu'),
      ));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Không xuất được bản sao lưu: $e')),
      );
    }
  }

  Future<void> _write() async {
    final plan = _plan;
    final store = _store;
    if (plan == null || store == null || !_backedUp) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ghi thay đổi?'),
        content: Text(
          'Sẽ sửa ${plan.total} tài liệu trên Firestore. Bạn đã có bản '
          'sao lưu để khôi phục nếu cần.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ghi'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _step = _Step.writing);
    try {
      await MigrationService(store).apply(plan);
      if (!mounted) return;
      setState(() {
        _written = plan.total;
        _step = _Step.done;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Ghi lỗi giữa chừng: $e. Quét lại để xem phần còn thiếu.';
        _step = _Step.preview;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_store == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Container(
      margin: widget.margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.sync_alt, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Chuyển dữ liệu sang lược đồ v2',
                  style: text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Gắn id tỉnh/loại hình cho địa danh, đổi trạng thái bài viết '
            'sang mã, sửa số lượt thích theo danh sách người thích, thay '
            'trường ngày dạng chữ bằng createdAt/updatedAt. Chạy lại nhiều '
            'lần không sinh dữ liệu trùng.',
            style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 14),
          ..._body(text),
        ],
      ),
    );
  }

  List<Widget> _body(TextTheme text) {
    switch (_step) {
      case _Step.idle:
        return [
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _scan,
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Quét dữ liệu'),
            ),
          ),
        ];
      case _Step.scanning || _Step.writing:
        return [
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(_step == _Step.scanning ? 'Đang quét...' : 'Đang ghi...'),
            ],
          ),
        ];
      case _Step.done:
        return [
          Text('Đã chuyển $_written tài liệu.'),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _scan,
              child: const Text('Quét lại'),
            ),
          ),
        ];
      case _Step.preview:
        final plan = _plan!;
        return [
          if (plan.isEmpty)
            const Text('Dữ liệu đã theo lược đồ v2, không có gì cần đổi.')
          else ...[
            Text(
              '${plan.total} tài liệu sẽ đổi:',
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            for (final e in plan.countByReason.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${e.key} (${plan.countByPath[e.key]}): '
                  '${e.value.entries.map((r) => '${r.value} ${r.key}').join(', ')}',
                ),
              ),
          ],
          if (plan.warnings.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Cần xem tay (${plan.warnings.length}):',
              style: const TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
            for (final w in plan.warnings.take(5)) Text('• $w'),
            if (plan.warnings.length > 5)
              Text('... và ${plan.warnings.length - 5} mục khác'),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton(onPressed: _scan, child: const Text('Quét lại')),
              if (!plan.isEmpty) ...[
                OutlinedButton.icon(
                  onPressed: _backup,
                  icon: const Icon(Icons.save_alt, size: 18),
                  label: const Text('Sao lưu JSON'),
                ),
                TextButton(
                  onPressed: () => _backup(copy: true),
                  child: const Text('Chép bản sao lưu'),
                ),
                FilledButton.icon(
                  onPressed: _backedUp ? _write : null,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: Text(
                    _backedUp ? 'Ghi thay đổi' : 'Ghi (cần sao lưu trước)',
                  ),
                ),
              ],
            ],
          ),
        ];
    }
  }
}
