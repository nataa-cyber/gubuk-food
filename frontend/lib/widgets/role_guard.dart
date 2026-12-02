import 'package:flutter/material.dart';
import '../services/api_service.dart';   // ← perbaikan import

/// Widget yang membatasi akses ke halaman admin.
class RoleGuard extends StatelessWidget {
  final Widget child;
  const RoleGuard({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final role = ApiService().currentUserRole; // 'admin' | 'user' | null
    if (role == 'admin') {
      return child;
    }
    // Bukan admin → tampilkan pesan “Access denied”
    return const Scaffold(
      body: Center(
        child: Text('Anda tidak diizinkan mengakses halaman ini.'),
      ),
    );
  }
}