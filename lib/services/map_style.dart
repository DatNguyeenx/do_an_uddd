import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/map_config.dart';

const vietnameseName = [
  'coalesce',
  ['get', 'name:vi'],
  ['get', 'name'],
];

Map<String, dynamic> localizeStyle(Map<String, dynamic> style) {
  for (final layer in style['layers'] as List? ?? const []) {
    if (layer is! Map) continue;
    final layout = layer['layout'];
    if (layout is! Map) continue;
    final field = layout['text-field'];
    if (field == null) continue;
    final text = jsonEncode(field);
    if (text.contains('name') && !text.contains('name:vi')) {
      layout['text-field'] = vietnameseName;
    }
  }
  return style;
}

class MapStyleLoader {
  MapStyleLoader({http.Client? client, this.url = MapConfig.styleUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String url;

  static final Map<String, String> _cache = {};

  Future<String> load() async {
    final cached = _cache[url];
    if (cached != null) return cached;
    try {
      final response = await _client
          .get(Uri.parse(url), headers: {'User-Agent': MapConfig.userAgent})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return url;
      final style = jsonDecode(utf8.decode(response.bodyBytes));
      if (style is! Map<String, dynamic>) return url;
      return _cache[url] = jsonEncode(localizeStyle(style));
    } catch (_) {
      return url;
    }
  }
}
