import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../constants/api_constants.dart';
import '../../models/order_model.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  final OrderModel order;

  const AdminOrderDetailScreen({super.key, required this.order});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  late String _currentStatus;
  bool _isLoading = false;

  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status.toLowerCase();
  }

  Future<void> _updateStatus(String nextStatus) async {
    setState(() => _isLoading = true);
    final result = await ApiService().updateOrderStatus(widget.order.id, nextStatus);
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() => _currentStatus = nextStatus);

      final message = nextStatus == 'dibatalkan'
          ? 'Pesanan berhasil ditolak / dibatalkan'
          : (result['message'] ?? 'Status berhasil diubah');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: nextStatus == 'dibatalkan'
              ? Colors.redAccent
              : AppColors.statusCompletedText,
        ),
      );
      Navigator.of(context).pop(true); // biar list reload
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal mengubah status'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final isDelivery = order.deliveryType.toLowerCase() == 'antar';
    final itemCount = order.items.fold<int>(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kembali
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Row(
                  children: const [
                    Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'Kembali ke pesanan',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Title
              Text(
                'Pesanan #${order.orderNumber}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textDark),
              ),
              const SizedBox(height: 4),

              // Date & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.createdAt ?? '-',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  StatusBadge(status: _currentStatus),
                ],
              ),
              const SizedBox(height: 18),

              // Card PELANGGAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PELANGGAN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.customerName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.customerPhone} • ${isDelivery ? 'Antar ke alamat' : 'Ambil sendiri'}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    if (isDelivery) ...[
                      const SizedBox(height: 6),
                      Text(
                        order.deliveryAddress,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.3),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Card Rincian menu
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rincian menu',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 14),

                    if (order.items.isEmpty)
                      const Text(
                        'Tidak ada item',
                        style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                      )
                    else
                      ...order.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildMenuDetailRow(item: item),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Catatan (kalau ada)
              if (order.notes != null && order.notes!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EFE4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Catatan: ${order.notes}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF574E45), fontStyle: FontStyle.italic),
                  ),
                ),
              if (order.notes != null && order.notes!.isNotEmpty) const SizedBox(height: 16),

              // Payment Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow('Subtotal ($itemCount item)', currencyFormatter.format(order.subtotal)),
                    const SizedBox(height: 8),
                    _buildSummaryRow('Ongkir', currencyFormatter.format(order.deliveryFee)),
                    const SizedBox(height: 8),
                    _buildSummaryRow('Biaya layanan', currencyFormatter.format(order.serviceFee)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total • ${order.paymentMethod.toUpperCase()}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        Text(
                          currencyFormatter.format(order.totalAmount),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action buttons (hanya muncul kalau status masih 'baru')
              if (_currentStatus == 'baru') ...[
                const Text(
                  'Terima pesanan untuk mulai menyiapkan menu.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 10),
                CustomButton(
                  text: 'Terima & proses pesanan',
                  isLoading: _isLoading,
                  onPressed: () => _updateStatus('diproses'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF2ECE4),
                      foregroundColor: AppColors.textDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isLoading ? null : () => _updateStatus('dibatalkan'),
                    child: const Text('Tolak pesanan', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ] else if (_currentStatus == 'diproses') ...[
                CustomButton(
                  text: 'Tandai Selesai',
                  isLoading: _isLoading,
                  onPressed: () => _updateStatus('selesai'),
                ),
              ],

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark)),
      ],
    );
  }

  Widget _buildMenuDetailRow({required OrderItemModel item}) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 44,
            height: 44,
            child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                ? Image.network(
                    ApiConstants.getImageUrl(item.imageUrl!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset('assets/images/ayam_bakar.jpg', fit: BoxFit.cover),
                  )
                : Image.asset('assets/images/ayam_bakar.jpg', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.menuName,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 2),
              Text(
                '${item.quantity} × ${currencyFormatter.format(item.price)}',
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        Text(
          currencyFormatter.format(item.subtotal),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ],
    );
  }
}