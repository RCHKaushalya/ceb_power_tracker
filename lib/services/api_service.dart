import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/schedule_model.dart';

class ApiService {
  /// API URL
  static const String _baseUrl = 'https://ceb-api.onrender.com';

  Future<List<PowerCut>> fetchSchedule({
    required String district,
    required String area,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/schedule?district=${Uri.encodeComponent(district)}&area=${Uri.encodeComponent(area)}',
    );

    try {
      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timed out.');
            },
          );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> cuts = data['power_cuts'];
        return cuts.map((json) => PowerCut.fromJson(json)).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on Exception catch (e) {
      throw Exception('Failed to load schedule: $e');
    }
  }

  // Fetch list of districts
  Future<List<String>> fetchDistricts() async {
    final url = Uri.parse('$_baseUrl/districts');
    final responce = await http.get(url);

    if (responce.statusCode == 200) {
      final List<dynamic> data = jsonDecode(responce.body);
      return data.cast<String>();
    }

    throw Exception('Failed to load districts');
  }

  // Fetch list of areas for a given district
  Future<List<String>> fetchAreas(String district) async {
    final url = Uri.parse(
      '$_baseUrl/areas?district=${Uri.encodeComponent(district)}',
    );
    final responce = await http.get(url);

    if (responce.statusCode == 200) {
      final List<dynamic> data = jsonDecode(responce.body);
      return data.cast<String>();
    }

    throw Exception('Failed to load areas for district: $district');
  }
}
