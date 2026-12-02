class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? address;
  final String? avatar;
  final String role; // 'admin' atau 'customer'
  final String? token;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.address,
    this.avatar,
    required this.role,
    this.token,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json, {String? token}) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      fullName: json['full_name'] ?? json['fullName'] ?? 'Pengguna',
      email: json['email'] ?? '',
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      avatar: json['avatar']?.toString(),
      role: json['role']?.toString().toLowerCase() ?? 'customer',
      token: token ?? json['token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'avatar': avatar,
      'role': role,
      'token': token,
    };
  }
}
