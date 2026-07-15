import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class DashboardService {
  Future<Map<String, dynamic>> getSummary(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/dashboard/summary'),
      headers: ApiConfig.getHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final responseData = jsonDecode(response.body);
      throw Exception(responseData['detail'] ?? 'Gagal mengambil ringkasan dashboard');
    }
  }

  Future<Map<String, dynamic>> getChartData(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/dashboard/chart'),
      headers: ApiConfig.getHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final responseData = jsonDecode(response.body);
      throw Exception(responseData['detail'] ?? 'Gagal mengambil data grafik dashboard');
    }
  }

  Future<List<dynamic>> getModelMetrics(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/dashboard/model-metrics'),
      headers: ApiConfig.getHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final responseData = jsonDecode(response.body);
      throw Exception(responseData['detail'] ?? 'Gagal mengambil data performa model');
    }
  }
}
