import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

import 'admin_dashboard_screen.dart';
import '../customer/customer_login_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap masukkan email admin dan kata sandi')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final result = await AuthService().login(email, password);
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: AppColors.statusCompletedText,
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo & AREA ADMIN Tag (Mockup 10)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: const TextSpan(
                      text: 'gubuk ',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                        letterSpacing: -0.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'food.',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2ECE4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'AREA ADMIN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Title (Mockup 10)
              const Text(
                'Kelola rasa.\nTumbuhkan usaha.',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Satu tempat untuk operasional Gubuk Food.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 18),

              // Hero Plate Image
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/ayam_bakar.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.primaryLight),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Subheader
              const Text(
                'Masuk sebagai admin',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Gunakan akun admin yang telah disetujui.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),

              // Email admin
              CustomTextField(
                label: 'Email admin',
                hint: 'admin@gubukfood.id',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const <String>[],
                enableSuggestions: false,
                autocorrect: false,
                enableIMEPersonalizedLearning: false,
              ),
              const SizedBox(height: 14),

              // Kata sandi dengan tombol "Lihat" (Mockup 10)
              CustomTextField(
                label: 'Kata sandi',
                hint: 'Masukkan kata sandi',
                controller: _passwordController,
                obscureText: _obscurePassword,
                autofillHints: const <String>[],
                enableSuggestions: false,
                autocorrect: false,
                enableIMEPersonalizedLearning: false,
                suffixIcon: TextButton(
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  child: Text(
                    _obscurePassword ? 'Lihat' : 'Tutup',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Lupa kata sandi?
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text(
                    'Lupa kata sandi?',
                    style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Masuk ke dashboard
              CustomButton(
                text: 'Masuk ke dashboard',
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 14),

              

              // Info Box Khusus Pengelola (Mockup 10)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF0EB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF2DED5)),
                ),
                child: const Text(
                  'Khusus pengelola Gubuk Food.\nPendaftaran memerlukan kode undangan pemilik.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.4),
                ),
              ),
              const SizedBox(height: 18),

              // Link Kembali ke Pelanggan
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const CustomerLoginScreen()),
                    );
                  },
                  child: const Text(
                    '← Kembali ke Pelanggan',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Footer
              const Center(
                child: Text('© 2026 Gubuk Food', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
