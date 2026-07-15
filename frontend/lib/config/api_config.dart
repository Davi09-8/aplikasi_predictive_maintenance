import 'dart:io' show Platform, HttpClient;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static String _baseUrl = 'http://127.0.0.1:8000';

  static String get baseUrl => _baseUrl;

  static Future<void> resolveBaseUrl() async {
    if (kIsWeb) {
      _baseUrl = 'http://localhost:8000';
      return;
    }
    
    final List<String> candidates = [];
    
    // 0. USB Reverse Port Forwarding (Prioritas utama jika HP Fisik dicolok kabel USB)
    candidates.add('http://localhost:8000');
    candidates.add('http://127.0.0.1:8000');
    
    // 1. IP Wi-Fi Laptop (Fallback untuk HP Fisik via Wi-Fi)
    candidates.add('http://10.20.27.117:8000');
    
    // 2. Loopback khusus Emulator Android & iOS
    try {
      if (Platform.isAndroid) {
        candidates.add('http://10.0.2.2:8000');
      } else if (Platform.isIOS) {
        candidates.add('http://localhost:8000');
      }
    } catch (_) {}

    for (final candidate in candidates) {
      try {
        final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 800);
        final request = await client.getUrl(Uri.parse(candidate));
        final response = await request.close();
        if (response.statusCode == 200) {
          _baseUrl = candidate;
          print('Resolved API Base URL: $_baseUrl');
          return;
        }
      } catch (_) {
        // Lanjut ke kandidat berikutnya jika gagal
      }
    }
    
    // Jika tidak ada yang merespon, gunakan kandidat pertama sebagai fallback default
    if (candidates.isNotEmpty) {
      _baseUrl = candidates.first;
    }
    print('No responsive API server found, fallback to: $_baseUrl');
  }
  
  // Headers helper
  static Map<String, String> getHeaders([String? token]) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
