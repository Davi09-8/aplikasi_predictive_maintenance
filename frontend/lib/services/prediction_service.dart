import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/prediction_model.dart';

class PredictionService {
  dynamic _parseResponse(http.Response response, String fallbackMessage) {
    try {
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      
      if (data is Map && data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is String) {
          throw Exception(detail);
        } else if (detail is List) {
          final errMsgs = detail.map((e) => e['msg'] ?? '').where((msg) => msg.toString().isNotEmpty).join(', ');
          throw Exception(errMsgs.isNotEmpty ? errMsgs : fallbackMessage);
        }
        throw Exception(fallbackMessage);
      }
      throw Exception(fallbackMessage);
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      if (response.statusCode >= 500) {
        throw Exception('Terjadi kesalahan internal pada server (HTTP ${response.statusCode})');
      } else {
        throw Exception('$fallbackMessage (HTTP ${response.statusCode})');
      }
    }
  }

  Future<PredictionModel> predictManual({
    required String token,
    required int machineId,
    required String type,
    required double airTemperature,
    required double processTemperature,
    required int rotationalSpeed,
    required double torque,
    required int toolWear,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/predict/manual'),
      headers: ApiConfig.getHeaders(token),
      body: jsonEncode({
        'machine_id': machineId,
        'type': type,
        'air_temperature': airTemperature,
        'process_temperature': processTemperature,
        'rotational_speed': rotationalSpeed,
        'torque': torque,
        'tool_wear': toolWear,
      }),
    );
    final responseData = _parseResponse(response, 'Gagal memproses prediksi');
    return PredictionModel.fromJson(responseData);
  }

  Future<List<PredictionModel>> uploadCsv({
    required String token,
    required List<int> fileBytes,
    required String fileName,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/predict/upload-csv');
    final request = http.MultipartRequest('POST', uri);
    
    request.headers.addAll(ApiConfig.getHeaders(token));
    request.headers.remove('Content-Type');

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = _parseResponse(response, 'Gagal memproses upload CSV');
    final List<dynamic> data = responseData;
    return data.map((json) => PredictionModel.fromJson(json)).toList();
  }

  Future<List<PredictionModel>> getPredictionHistory(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/predictions/history'),
      headers: ApiConfig.getHeaders(token),
    );
    final responseData = _parseResponse(response, 'Gagal mengambil riwayat prediksi');
    final List<dynamic> data = responseData;
    return data.map((json) => PredictionModel.fromJson(json)).toList();
  }

  Future<PredictionModel> getPredictionDetail(int id, String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/predictions/$id'),
      headers: ApiConfig.getHeaders(token),
    );
    final responseData = _parseResponse(response, 'Gagal mengambil detail prediksi');
    return PredictionModel.fromJson(responseData);
  }
}
