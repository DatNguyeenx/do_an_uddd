const _withDiacritics =
    'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _withoutDiacritics =
    'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

final Map<String, String> _diacriticMap = {
  for (var i = 0; i < _withDiacritics.length; i++)
    _withDiacritics[i]: _withoutDiacritics[i],
};

/// Chuyển về chữ thường và bỏ dấu tiếng Việt để tìm kiếm gần đúng
/// (vd: "Hạ Long" → "ha long").
String normalizeVietnamese(String input) {
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_diacriticMap[char] ?? char);
  }
  return buffer.toString();
}

/// Định dạng ngày kiểu Việt Nam: 05/09/2026.
String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

/// Đọc ngày dạng `dd/MM/yyyy` (trường `date` của dữ liệu cũ). Sai định dạng
/// thì trả về `null`.
DateTime? parseVietnameseDate(String? text) {
  final m =
      RegExp(r'^\s*(\d{1,2})/(\d{1,2})/(\d{4})\s*$').firstMatch(text ?? '');
  if (m == null) return null;
  final day = int.parse(m[1]!);
  final month = int.parse(m[2]!);
  final date = DateTime(int.parse(m[3]!), month, day);
  // DateTime tự cộng dồn ngày tràn (31/02 thành 03/03), nên kiểm lại.
  if (date.day != day || date.month != month) return null;
  return date;
}

/// Thời gian tương đối cho bình luận: "Vừa xong", "5 phút trước"... Quá 7
/// ngày thì hiện ngày.
String relativeTime(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'Vừa xong';
  if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
  if (diff.inDays < 1) return '${diff.inHours} giờ trước';
  if (diff.inDays <= 7) return '${diff.inDays} ngày trước';
  return formatDate(time);
}
