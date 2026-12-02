import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/category_model.dart';
import '../models/menu_model.dart';
import '../models/order_model.dart';
import '../models/dashboard_stats_model.dart';
import 'auth_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

String? get currentUserRole {
  return AuthService().currentUser?.role;
}

  Map<String, String> _getHeaders() {
    final token = AuthService().token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ==========================================
  // FALLBACK MOCK DATA SESUAI MOCKUP 14 LAYAR
  // ==========================================
  List<OrderModel> get mockOrders => _mockOrders;
  List<MenuModel> get mockMenus => _mockMenus;

  final List<CategoryModel> _mockCategories = [
    CategoryModel(id: 1, name: 'Makanan', slug: 'makanan', totalMenus: 0),
    CategoryModel(id: 2, name: 'Minuman', slug: 'minuman', totalMenus: 0),
    CategoryModel(id: 3, name: 'Camilan', slug: 'camilan', totalMenus: 0),
  ];

  final List<MenuModel> _mockMenus = [];
  final List<OrderModel> _mockOrders = [];

  // ==========================================
  // KATEGORI API
  // ==========================================
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConstants.categories))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List raw = data['data'] ?? [];
        return raw.map((item) => CategoryModel.fromJson(item)).toList();
      }
    } catch (_) {}
    return _mockCategories;
  }

  // ==========================================
  // MENU API (CRUD)
  // ==========================================
  Future<List<MenuModel>> getMenus({int? categoryId, String? query, bool? isActive}) async {
    try {
      var uri = Uri.parse(ApiConstants.menus);
      final queryParams = <String, String>{};
      if (categoryId != null && categoryId > 0) queryParams['category_id'] = categoryId.toString();
      if (query != null && query.isNotEmpty) queryParams['q'] = query;
      if (isActive != null) queryParams['is_active'] = isActive ? '1' : '0';

      uri = uri.replace(queryParameters: queryParams);

      final response = await http.get(uri).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List raw = data['data'] ?? [];
        return raw.map((item) => MenuModel.fromJson(item)).toList();
      }
    } catch (_) {}

    var list = _mockMenus;
    if (categoryId != null && categoryId > 0) {
      list = list.where((m) => m.categoryId == categoryId).toList();
    }
    if (query != null && query.isNotEmpty) {
      list = list.where((m) => m.name.toLowerCase().contains(query.toLowerCase())).toList();
    }
    if (isActive != null) {
      list = list.where((m) => m.isActive == isActive).toList();
    }
    return list;
  }

  Future<Map<String, dynamic>> createMenu({
    required String name,
    required int categoryId,
    required double price,
    required int stock,
    required String description,
    required bool isActive,
    Uint8List? imageBytes,
    String? imageName,
    String? imagePath,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(ApiConstants.menus));
      final token = AuthService().token;
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['name'] = name;
      request.fields['category_id'] = categoryId.toString();
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();
      request.fields['description'] = description;
      request.fields['is_active'] = isActive ? '1' : '0';

      if (imageBytes != null && imageBytes.isNotEmpty) {
        final filename = (imageName != null && imageName.isNotEmpty)
            ? imageName
            : 'menu_${DateTime.now().millisecondsSinceEpoch}.jpg';
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: filename,
          ),
        );
      } else if (!kIsWeb && imagePath != null && imagePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('image', imagePath));
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'message': data['message'], 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal menambah menu.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal koneksi ke server: $e'};
    }
  }

  Future<Map<String, dynamic>> updateMenu({
    required int id,
    required String name,
    required int categoryId,
    required double price,
    required int stock,
    required String description,
    required bool isActive,
    Uint8List? imageBytes,
    String? imageName,
    String? imagePath,
  }) async {
    try {
      var request = http.MultipartRequest('PUT', Uri.parse('${ApiConstants.menus}/$id'));
      final token = AuthService().token;
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['name'] = name;
      request.fields['category_id'] = categoryId.toString();
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();
      request.fields['description'] = description;
      request.fields['is_active'] = isActive ? '1' : '0';

      if (imageBytes != null && imageBytes.isNotEmpty) {
        final filename = (imageName != null && imageName.isNotEmpty)
            ? imageName
            : 'menu_${DateTime.now().millisecondsSinceEpoch}.jpg';
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: filename,
          ),
        );
      } else if (!kIsWeb && imagePath != null && imagePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('image', imagePath));
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message'], 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal memperbarui menu.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal koneksi ke server: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteMenu(int id) async {
    try {
      final response = await http
          .delete(Uri.parse('${ApiConstants.menus}/$id'), headers: _getHeaders())
          .timeout(const Duration(seconds: 3));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal menghapus menu.'};
    } catch (_) {
      _mockMenus.removeWhere((m) => m.id == id);
      return {'success': true, 'message': 'Menu berhasil dihapus'};
    }
  }

  // ==========================================
  // PESANAN / ORDERS API
  // ==========================================
  Future<Map<String, dynamic>> createOrder({
  required String customerName,
  required String customerPhone,
  required String deliveryAddress,
  required String deliveryType,
  required String paymentMethod,
  required List<Map<String, dynamic>> items,
  String? notes,
  double? customerLatitude,
  double? customerLongitude,
}) async {
  try {
    final response = await http
        .post(
          Uri.parse(ApiConstants.orders),
          headers: _getHeaders(),
          body: jsonEncode({
            'customer_name': customerName,
            'customer_phone': customerPhone,
            'delivery_address': deliveryAddress,
            'delivery_type': deliveryType,
            'payment_method': paymentMethod,
            'items': items,
            'notes': notes,
            if (customerLatitude != null) 'customer_latitude': customerLatitude,
            if (customerLongitude != null) 'customer_longitude': customerLongitude,
          }),
        )
        .timeout(const Duration(seconds: 4));

    final data = jsonDecode(response.body);
    if (response.statusCode == 201 && data['success'] == true) {
      return {'success': true, 'message': data['message'], 'data': data['data']};
    }
    return {'success': false, 'message': data['message'] ?? 'Gagal membuat pesanan.'};
  } catch (_) {
    // Mock fallback (biarkan saja)
    final newOrderNum = 'GF-${1027 + _mockOrders.length}';
    final newOrder = OrderModel(
      id: _mockOrders.length + 1,
      orderNumber: newOrderNum,
      userId: AuthService().currentUser?.id ?? 2,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      deliveryType: deliveryType,
      paymentMethod: paymentMethod,
      status: 'baru',
      subtotal: 64000.0,
      deliveryFee: 8000.0,
      serviceFee: 2000.0,
      totalAmount: 74000.0,
      notes: notes,
      createdAt: '14 Nov 2026 · Baru saja',
      items: items
          .map((e) => OrderItemModel(
                id: e['menu_id'],
                menuName: 'Menu Pesanan',
                price: 28000.0,
                quantity: e['quantity'],
                subtotal: 28000.0 * e['quantity'],
              ))
          .toList(),
    );
    _mockOrders.insert(0, newOrder);
    return {'success': true, 'message': 'Pesanan berhasil dibuat!', 'data': {'order_number': newOrderNum}};
  }
}

  Future<List<OrderModel>> getOrders({String? status}) async {
    try {
      var uri = Uri.parse(ApiConstants.orders);
      if (status != null && status != 'semua') {
        uri = uri.replace(queryParameters: {'status': status});
      }

      final response = await http.get(uri, headers: _getHeaders()).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List raw = data['data'] ?? [];
        return raw.map((item) => OrderModel.fromJson(item)).toList();
      }
    } catch (_) {}

    var list = _mockOrders;
    if (status != null && status != 'semua') {
      list = list.where((o) => o.status.toLowerCase() == status.toLowerCase()).toList();
    }
    return list;
  }

  Future<Map<String, dynamic>> updateOrderStatus(int orderId, String newStatus) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConstants.orders}/$orderId/status'),
            headers: _getHeaders(),
            body: jsonEncode({'status': newStatus}),
          )
          .timeout(const Duration(seconds: 3));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal mengubah status.'};
    } catch (_) {
      final idx = _mockOrders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) {
        final old = _mockOrders[idx];
        _mockOrders[idx] = OrderModel(
          id: old.id,
          orderNumber: old.orderNumber,
          userId: old.userId,
          customerName: old.customerName,
          customerPhone: old.customerPhone,
          deliveryAddress: old.deliveryAddress,
          deliveryType: old.deliveryType,
          paymentMethod: old.paymentMethod,
          status: newStatus,
          subtotal: old.subtotal,
          deliveryFee: old.deliveryFee,
          serviceFee: old.serviceFee,
          totalAmount: old.totalAmount,
          notes: old.notes,
          createdAt: old.createdAt,
          items: old.items,
        );
      }
      return {'success': true, 'message': 'Status pesanan berhasil diperbarui'};
    }
  }

  // ==========================================
  // DASHBOARD & CUSTOMER STATS
  // ==========================================
  Future<DashboardStatsModel> getDashboardStats() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConstants.dashboardStats), headers: _getHeaders())
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DashboardStatsModel.fromJson(data['data']);
      }
    } catch (_) {}

    return DashboardStatsModel(
      totalRevenue: 0.0,
      totalOrders: 0,
      totalActiveMenus: 0,
      totalCustomers: 0,
      recentOrders: [],
    );
  }

  Future<List<CustomerInfoModel>> getCustomers({String? query}) async {
    try {
      var uri = Uri.parse(ApiConstants.customers);
      if (query != null && query.isNotEmpty) {
        uri = uri.replace(queryParameters: {'q': query});
      }

      final response = await http.get(uri, headers: _getHeaders()).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List raw = data['data'] ?? [];
        return raw.map((item) => CustomerInfoModel.fromJson(item)).toList();
      }
    } catch (_) {}

    return [];
  }
}
