class BaseHttpRequestConfig {
  // Local backend from the emulator:
  // flutter run --dart-define=API_URL=http://10.0.2.2:8080
  static const String baseUrl = String.fromEnvironment('API_URL',
      defaultValue: 'https://bookapp.aesaglik.com');
}
