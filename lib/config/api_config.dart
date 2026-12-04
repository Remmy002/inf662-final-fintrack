/// Único lugar donde se configura la API.
///
/// - Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
/// - Celular real: usa la IP de tu PC en la red WiFi (ej. 192.168.1.10).
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://10.0.2.2:8000/api';
  static const Duration timeout = Duration(seconds: 15);
}
