import 'package:flutter/foundation.dart';

class ApiConstants {
  // Base URL konfigurasi
  // Untuk Windows/Web/Desktop: localhost
  // Untuk Android Emulator: 10.0.2.2
  // Untuk HP Fisik: ganti dengan IP laptop Anda (misal http://192.168.1.5:5000)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  // Endpoints
  static String get login => '$baseUrl/api/auth/login';
  static String get register => '$baseUrl/api/auth/register';
  static String get registerAdmin => '$baseUrl/api/auth/register-admin';
  static String get profile => '$baseUrl/api/auth/profile';

  static String get categories => '$baseUrl/api/categories';
  static String get menus => '$baseUrl/api/menus';
  static String get orders => '$baseUrl/api/orders';
  static String get dashboardStats => '$baseUrl/api/stats/dashboard';
  static String get customers => '$baseUrl/api/stats/customers';

  // Helper untuk melengkapi path gambar dari backend
  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) {
      return '';
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$baseUrl$cleanPath';
  }
}
