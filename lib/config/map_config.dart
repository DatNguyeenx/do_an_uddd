class MapConfig {
  static const mapKey = String.fromEnvironment('GOONG_MAP_KEY');
  static const apiKey = String.fromEnvironment('GOONG_API_KEY');

  static const restBaseUrl = 'https://rsapi.goong.io';
  static const styleBaseUrl =
      'https://tiles.goong.io/assets/goong_map_web.json';

  static bool get hasKeys => mapKey.isNotEmpty && apiKey.isNotEmpty;

  static String get styleUrl => '$styleBaseUrl?api_key=$mapKey';
}
