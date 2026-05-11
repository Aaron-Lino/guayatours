import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse(Config.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email.trim(), "password": password.trim()}),
    );

    print('LOGIN STATUS => ${response.statusCode}');
    print('LOGIN BODY => ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);

      final token = data['access_token'];
      if (token == null) {
        throw Exception('Token no recibido del backend');
      }

      final prefs = await SharedPreferences.getInstance();

      // ✅ guardar token SI O SI con la key "token"
      await prefs.setString('token', token);

      // ✅ guardar name si el backend lo envía
      if (data['user'] != null && data['user']['name'] != null) {
        await prefs.setString('name', data['user']['name']);
      }

      // ✅ devolver user si viene, si no devolver mapa vacío
      if (data['user'] != null) {
        return Map<String, dynamic>.from(data['user']);
      }

      return {};
    } else {
      throw Exception(response.body);
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
