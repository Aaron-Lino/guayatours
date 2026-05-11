// lib/services/config.dart
class Config {
  // Cambia esta IP por la de tu PC
  static const String baseUrl = 'http://192.168.2.150:3000';

  // Endpoints
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';

  // PERFIL (GET)
  static const String profile = '$baseUrl/auth/user/profile';

  // PERFIL (PATCH) - lo dejamos para cuando hagamos editar
  static const String updateProfile = '$baseUrl/user/profile';
}
