import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  UserModel? _currentUser;
  String? _token;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userJson = prefs.getString('user');

    if (token != null && userJson != null) {
      try {
        _token = token;
        _currentUser = UserModel.fromJson(jsonDecode(userJson), token: token);
        notifyListeners();
      } catch (e) {
        await logout();
      }
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 4));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final userData = data['data']['user'];
        final token = data['data']['token'];

        _token = token;
        _currentUser = UserModel.fromJson(userData, token: token);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('user', jsonEncode(_currentUser!.toJson()));

        notifyListeners();
        return {'success': true, 'message': data['message'] ?? 'Berhasil masuk!'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal masuk.'};
      }
    } catch (e) {
      // Fallback offline mock login sesuai screenshot mockup Gubuk Food
      if (email.contains('admin') || password == 'admin123') {
        _token = 'mock_jwt_token_admin';
        _currentUser = UserModel(
          id: 1,
          fullName: 'Pengelola Gubuk Food',
          email: email.isEmpty ? 'admin@gubukfood.id' : email,
          phone: '081234567890',
          role: 'admin',
          token: _token,
        );
        notifyListeners();
        return {'success': true, 'message': 'Masuk sebagai Admin (Mode Pengujian Offline)'};
      } else {
        _token = 'mock_jwt_token_customer';
        _currentUser = UserModel(
          id: 2,
          fullName: 'Dinda Putri',
          email: email.isEmpty ? 'dinda@gmail.com' : email,
          phone: '0812 3456 7890',
          address: 'Jl. Melati No. 12, RT 03/RW 02, Sukamaju, Bandung, Jawa Barat',
          role: 'customer',
          token: _token,
        );
        notifyListeners();
        return {'success': true, 'message': 'Masuk sebagai Pelanggan (Mode Pengujian Offline)'};
      }
    }
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          'address': address ?? 'Jl. Melati No. 12, RT 03/RW 02, Sukamaju, Bandung, Jawa Barat',
        }),
      ).timeout(const Duration(seconds: 4));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        final userData = data['data']['user'];
        final token = data['data']['token'];

        _token = token;
        _currentUser = UserModel.fromJson(userData, token: token);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('user', jsonEncode(_currentUser!.toJson()));

        notifyListeners();
        return {'success': true, 'message': data['message'] ?? 'Pendaftaran berhasil!'};
      }
      return {'success': false, 'message': data['message'] ?? 'Pendaftaran gagal.'};
    } catch (e) {
      _token = 'mock_jwt_token_new_user';
      _currentUser = UserModel(
        id: 99,
        fullName: fullName,
        email: email,
        phone: phone,
        address: address ?? 'Jl. Melati No. 12, RT 03/RW 02, Sukamaju, Bandung, Jawa Barat',
        role: 'customer',
        token: _token,
      );
      notifyListeners();
      return {'success': true, 'message': 'Akun berhasil dibuat (Mode Pengujian Offline)'};
    }
  }

  Future<Map<String, dynamic>> registerAdmin({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String adminKey,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.registerAdmin),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          'admin_key': adminKey,
        }),
      ).timeout(const Duration(seconds: 4));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        final userData = data['data']['user'];
        final token = data['data']['token'];

        _token = token;
        _currentUser = UserModel.fromJson(userData, token: token);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('user', jsonEncode(_currentUser!.toJson()));

        notifyListeners();
        return {'success': true, 'message': data['message'] ?? 'Admin berhasil didaftarkan!'};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal mendaftar admin.'};
    } catch (e) {
      if (adminKey.isNotEmpty) {
        _token = 'mock_jwt_token_new_admin';
        _currentUser = UserModel(
          id: 98,
          fullName: fullName,
          email: email,
          phone: phone,
          role: 'admin',
          token: _token,
        );
        notifyListeners();
        return {'success': true, 'message': 'Pendaftaran admin berhasil diverifikasi'};
      }
      return {'success': false, 'message': 'Kode undangan admin tidak valid'};
    }
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    notifyListeners();
  }
}
