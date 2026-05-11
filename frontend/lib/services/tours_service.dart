import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tourModel.dart';
import 'config.dart';

class ToursService {
  static Future<List<TourModel>> getTours() async {
    final res = await http.get(
      Uri.parse('${Config.baseUrl}/tours'),
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);

      if (decoded is List) {
        return decoded
            .map((e) => TourModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw Exception('Respuesta inválida: se esperaba lista de tours');
    }

    throw Exception(res.body);
  }

  static Future<TourModel> getTourById(String id) async {
    final res = await http.get(
      Uri.parse('${Config.baseUrl}/tours/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      return TourModel.fromJson(decoded as Map<String, dynamic>);
    }

    throw Exception(res.body);
  }
}
