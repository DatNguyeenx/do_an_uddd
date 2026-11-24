class MapsConfig {
  static const apiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyALKM5Q89C-0nUrkkXG-5xQbB5QcE2I6Tg',
  );

  static const androidPackage = 'com.example.viet_di';

  static const androidCertSha1 = String.fromEnvironment(
    'GOOGLE_MAPS_ANDROID_CERT',
    defaultValue: 'E1B4B8E96993E7263BC2138B7EF9BD5CAB5FC1E7',
  );
}
