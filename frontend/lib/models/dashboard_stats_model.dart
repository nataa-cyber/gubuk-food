import 'order_model.dart';

class DashboardStatsModel {
  final double totalRevenue;
  final int totalOrders;
  final int totalActiveMenus;
  final int totalCustomers;
  final List<OrderModel> recentOrders;

  DashboardStatsModel({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalActiveMenus,
    required this.totalCustomers,
    this.recentOrders = const [],
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    var rawOrders = json['recent_orders'];
    List<OrderModel> orders = [];
    if (rawOrders is List) {
      orders = rawOrders.map((o) => OrderModel.fromJson(o)).toList();
    }

    return DashboardStatsModel(
      totalRevenue: json['total_revenue'] is num
          ? (json['total_revenue'] as num).toDouble()
          : double.tryParse(json['total_revenue']?.toString() ?? '1280000') ?? 1280000.0,
      totalOrders: json['total_orders'] is int
          ? json['total_orders']
          : int.tryParse(json['total_orders']?.toString() ?? '24') ?? 24,
      totalActiveMenus: json['total_active_menus'] is int
          ? json['total_active_menus']
          : int.tryParse(json['total_active_menus']?.toString() ?? '18') ?? 18,
      totalCustomers: json['total_customers'] is int
          ? json['total_customers']
          : int.tryParse(json['total_customers']?.toString() ?? '128') ?? 128,
      recentOrders: orders,
    );
  }
}

class CustomerInfoModel {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String? address;
  final int totalOrders;
  final double totalSpent;

  CustomerInfoModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.address,
    required this.totalOrders,
    required this.totalSpent,
  });

  factory CustomerInfoModel.fromJson(Map<String, dynamic> json) {
    return CustomerInfoModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      fullName: json['full_name'] ?? 'Pelanggan',
      email: json['email'] ?? '-',
      phone: json['phone']?.toString() ?? '-',
      address: json['address']?.toString(),
      totalOrders: json['total_orders'] is int
          ? json['total_orders']
          : int.tryParse(json['total_orders']?.toString() ?? '0') ?? 0,
      totalSpent: json['total_spent'] is num
          ? (json['total_spent'] as num).toDouble()
          : double.tryParse(json['total_spent']?.toString() ?? '0') ?? 0.0,
    );
  }
}
