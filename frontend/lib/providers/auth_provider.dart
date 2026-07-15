import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  String? _token;
  String? _role;
  String? _username;
  String? _namaLengkap;
  String? _email;
  DateTime? _createdAt;
  bool _isLoading = false;
  String? _errorMessage;

  String? get token => _token;
  String? get role => _role;
  String? get username => _username;
  String? get namaLengkap => _namaLengkap;
  String? get email => _email;
  DateTime? get createdAt => _createdAt;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _token != null;
  bool get isAdmin => _role == 'admin';

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();
    try {
      final res = await _authService.login(username, password);
      _token = res['access_token'];
      _role = res['role'];
      _username = res['username'];
      _namaLengkap = res['nama_lengkap'];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String namaLengkap,
    required String role,
    required String email,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.register(
        username: username,
        password: password,
        namaLengkap: namaLengkap,
        role: role,
        email: email,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> getProfile() async {
    if (_token == null) return false;
    _setLoading(true);
    _clearError();
    try {
      final res = await _authService.getProfile(_token!);
      _role = res['role'];
      _username = res['username'];
      _namaLengkap = res['nama_lengkap'];
      _email = res['email'];
      if (res['created_at'] != null) {
        _createdAt = DateTime.parse(res['created_at']);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({required String namaLengkap, String? password}) async {
    if (_token == null) return false;
    _setLoading(true);
    _clearError();
    try {
      final res = await _authService.updateProfile(_token!, namaLengkap, password);
      _namaLengkap = res['nama_lengkap'];
      _email = res['email'];
      if (res['created_at'] != null) {
        _createdAt = DateTime.parse(res['created_at']);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _token = null;
    _role = null;
    _username = null;
    _namaLengkap = null;
    _email = null;
    _createdAt = null;
    _errorMessage = null;
    notifyListeners();
  }
}
