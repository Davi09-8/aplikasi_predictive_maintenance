import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AuthService {
  Map<String, dynamic> _parseResponse(http.Response response, String fallbackMessage) {
    try {
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (data is Map<String, dynamic>) {
          return data;
        }
        return {'data': data};
      }
      
      if (data is Map && data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is String) {
          throw Exception(detail);
        } else if (detail is List) {
          // Handle list of validation errors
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

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: ApiConfig.getHeaders(),
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );
    return _parseResponse(response, 'Gagal login');
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String namaLengkap,
    required String role,
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: ApiConfig.getHeaders(),
      body: jsonEncode({
        'username': username,
        'password': password,
        'nama_lengkap': namaLengkap,
        'role': role,
        'email': email,
      }),
    );
    return _parseResponse(response, 'Gagal registrasi');
  }

  Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
      headers: ApiConfig.getHeaders(token),
    );
    return _parseResponse(response, 'Gagal mengambil data profil');
  }

  Future<Map<String, dynamic>> updateProfile(
    String token,
    String namaLengkap,
    String? password,
  ) async {
    final Map<String, dynamic> bodyData = {
      'nama_lengkap': namaLengkap,
    };
    if (password != null && password.trim().isNotEmpty) {
      bodyData['password'] = password;
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
      headers: ApiConfig.getHeaders(token),
      body: jsonEncode(bodyData),
    );
    return _parseResponse(response, 'Gagal memperbarui profil');
  }
}

