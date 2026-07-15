import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/machine_model.dart';

class MachineService {
  Future<List<MachineModel>> getMachines(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/machines'),
      headers: ApiConfig.getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => MachineModel.fromJson(json)).toList();
    } else {
      final responseData = jsonDecode(response.body);
      throw Exception(responseData['detail'] ?? 'Gagal mengambil data mesin');
    }
  }

  Future<MachineModel> getMachine(int id, String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/machines/$id'),
      headers: ApiConfig.getHeaders(token),
    );

    if (response.statusCode == 200) {
      return MachineModel.fromJson(jsonDecode(response.body));
    } else {
      final responseData = jsonDecode(response.body);
      throw Exception(responseData['detail'] ?? 'Gagal mengambil detail mesin');
    }
  }

  Future<MachineModel> createMachine(
    String token,
    String productId,
    String type,
    String namaMesin,
    String lokasiLini,
  ) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/machines'),
      headers: ApiConfig.getHeaders(token),
      body: jsonEncode({
        'product_id': productId,
        'type': type,
        'nama_mesin': namaMesin,
        'lokasi_lini': lokasiLini,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      return MachineModel.fromJson(responseData);
    } else {
      throw Exception(responseData['detail'] ?? 'Gagal menambahkan mesin');
    }
  }

  Future<MachineModel> updateMachine(
    int id,
    String token,
    String productId,
    String type,
    String namaMesin,
    String lokasiLini,
  ) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/machines/$id'),
      headers: ApiConfig.getHeaders(token),
      body: jsonEncode({
        'product_id': productId,
        'type': type,
        'nama_mesin': namaMesin,
        'lokasi_lini': lokasiLini,
      }),
    );

    final responseData = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return MachineModel.fromJson(responseData);
    } else {
      throw Exception(responseData['detail'] ?? 'Gagal memperbarui mesin');
    }
  }

  Future<void> deleteMachine(int id, String token) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/machines/$id'),
      headers: ApiConfig.getHeaders(token),
    );

    if (response.statusCode != 200) {
      final responseData = jsonDecode(response.body);
      throw Exception(responseData['detail'] ?? 'Gagal menghapus mesin');
    }
  }
}
