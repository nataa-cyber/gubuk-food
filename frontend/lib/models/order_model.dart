class OrderItemModel {
  final int id;
  final int? menuId;
  final String menuName;
  final double price;
  final int quantity;
  final double subtotal;
  final String? imageUrl;

  OrderItemModel({
    required this.id,
    this.menuId,
    required this.menuName,
    required this.price,
    required this.quantity,
    required this.subtotal,
    this.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      menuId: json['menu_id'] is int ? json['menu_id'] : int.tryParse(json['menu_id']?.toString() ?? ''),
      menuName: json['menu_name'] ?? 'Menu Kuliner',
      price: json['price'] is num
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      subtotal: json['subtotal'] is num
          ? (json['subtotal'] as num).toDouble()
          : double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class OrderModel {
  final int id;
  final String orderNumber;
  final int userId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String deliveryType; // 'antar' atau 'ambil'
  final String paymentMethod; // 'qris', 'transfer', 'tunai'
  final String status; // 'baru', 'diproses', 'selesai', 'dibatalkan'
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double totalAmount;
  final String? notes;
  final String? createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.deliveryType,
    required this.paymentMethod,
    required this.status,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.totalAmount,
    this.notes,
    this.createdAt,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'];
    List<OrderItemModel> parsedItems = [];
    if (rawItems is List) {
      parsedItems = rawItems.map((item) => OrderItemModel.fromJson(item)).toList();
    }

    return OrderModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      orderNumber: json['order_number'] ?? 'GF-0000',
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      customerName: json['customer_name'] ?? 'Pelanggan',
      customerPhone: json['customer_phone'] ?? '-',
      deliveryAddress: json['delivery_address'] ?? '-',
      deliveryType: json['delivery_type'] ?? 'antar',
      paymentMethod: json['payment_method'] ?? 'qris',
      status: json['status']?.toString().toLowerCase() ?? 'baru',
      subtotal: json['subtotal'] is num
          ? (json['subtotal'] as num).toDouble()
          : double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0.0,
      deliveryFee: json['delivery_fee'] is num
          ? (json['delivery_fee'] as num).toDouble()
          : double.tryParse(json['delivery_fee']?.toString() ?? '0') ?? 0.0,
      serviceFee: json['service_fee'] is num
          ? (json['service_fee'] as num).toDouble()
          : double.tryParse(json['service_fee']?.toString() ?? '0') ?? 0.0,
      totalAmount: json['total_amount'] is num
          ? (json['total_amount'] as num).toDouble()
          : double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
      items: parsedItems,
    );
  }
}
