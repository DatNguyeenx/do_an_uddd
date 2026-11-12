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
