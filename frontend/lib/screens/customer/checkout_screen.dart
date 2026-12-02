import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../models/cart_item_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import 'customer_home_screen.dart';
import '../../widgets/custom_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  double? _customerLatitude;
  double? _customerLongitude;

  static const double _storeLatitude = -6.415321516468766;
  static const double _storeLongitude = 106.8585307629516;

  String _customerName = 'Dinda Putri';
  String _selectedPaymentMethod = 'qris';
  String _customerPhone = '0812 3456 7890';
  String _address = 'Jl. Melati No. 12, RT 03/RW 02\nSukamaju, Bandung, Jawa Barat';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    if (user != null) {
      _customerName = user.fullName;
      if (user.phone != null && user.phone!.isNotEmpty) _customerPhone = user.phone!;
      if (user.address != null && user.address!.isNotEmpty) _address = user.address!;
    }
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0;

    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLon = (lon2 - lon1) * math.pi / 180;

    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.pow(math.sin(dLon / 2), 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  void _updateDeliveryDistance() {
    if (_customerLatitude == null || _customerLongitude == null) return;

    final distance = _calculateDistance(
      _storeLatitude,
      _storeLongitude,
      _customerLatitude!,
      _customerLongitude!,
    );

    CartService().setDeliveryDistance(distance);
  }

  void _showEditAddressDialog() {
    final nameCtrl = TextEditingController(text: _customerName);
    final phoneCtrl = TextEditingController(text: _customerPhone);
    final addrCtrl = TextEditingController(text: _address);

    final latitudeCtrl = TextEditingController(
      text: _customerLatitude?.toString() ?? '',
    );

    final longitudeCtrl = TextEditingController(
      text: _customerLongitude?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Ubah Alamat Pengiriman',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Telepon'),
              ),
              TextField(
                controller: addrCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              TextField(
                controller: latitudeCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: const InputDecoration(labelText: 'Latitude'),
              ),
              TextField(
                controller: longitudeCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: const InputDecoration(labelText: 'Longitude'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 196, 76, 36),
            ),
            onPressed: () {
              final latitude = double.tryParse(latitudeCtrl.text);
              final longitude = double.tryParse(longitudeCtrl.text);

              if (latitude == null ||
                  longitude == null ||
                  latitude < -90 ||
                  latitude > 90 ||
                  longitude < -180 ||
                  longitude > 180) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Masukkan koordinat lokasi yang valid.'),
                  ),
                );
                return;
              }

              setState(() {
                _customerName = nameCtrl.text;
                _customerPhone = phoneCtrl.text;
                _address = addrCtrl.text;
                _customerLatitude = latitude;
                _customerLongitude = longitude;
              });

              _updateDeliveryDistance();
              Navigator.of(ctx).pop();
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder() async {
    final cart = CartService();
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang belanja kosong! Silakan pilih menu terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final itemsPayload = cart.items
        .map((e) => {'menu_id': e.menu.id, 'quantity': e.quantity})
        .toList();

    final result = await ApiService().createOrder(
  customerName: _customerName,
  customerPhone: _customerPhone,
  deliveryAddress: _address,
  deliveryType: 'antar',
  paymentMethod: _selectedPaymentMethod,
  items: itemsPayload,
  customerLatitude: _customerLatitude,
  customerLongitude: _customerLongitude,
);

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (result['success'] == true) {
      final orderNum = result['data']?['order_number'] ?? 'GF-1024';
      cart.clear();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: AppColors.statusCompletedBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.statusCompletedText, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pesanan Berhasil Dibuat!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Nomor Pesanan: #$orderNum',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pesananmu telah masuk ke dapur Gubuk Food dan siap diproses oleh admin.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Selesai & Kembali ke Menu',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal membuat pesanan.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService();

    final subtotal = cart.subtotal;
    final ongkir = cart.items.isNotEmpty ? cart.deliveryFee : 0.0;
    final biayaLayanan = cart.items.isNotEmpty ? cart.serviceFee : 0.0;
    final totalPembayaran = cart.items.isNotEmpty ? cart.totalAmount : 0.0;
    final jarak = cart.deliveryDistanceKm;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark, size: 18),
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Checkout',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
            ),
            SizedBox(height: 1),
            Text(
              'Satu langkah lagi menuju rasa favoritmu.',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card 1: Alamat Pengiriman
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text(
                            'Alamat pengiriman',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: _showEditAddressDialog,
                        child: const Text(
                          'Ubah',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$_customerName • $_customerPhone',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _address,
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section: Pesanan kamu
            const Text(
              'Pesanan kamu',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 12),

            if (cart.items.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.shopping_bag_outlined, size: 48, color: AppColors.textLight),
                    const SizedBox(height: 12),
                    const Text(
                      'Keranjang Belanja Masih Kosong',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pilih menu di katalog Gubuk Food terlebih dahulu sebelum checkout.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
                      ),
                      child: const Text('Lihat Menu Kuliner', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              )
            else
              ...cart.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildOrderItemCard(item: item),
                ),
              ),
            const SizedBox(height: 20),

            // Section: Pengiriman
            const Text(
              'Pengiriman',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.textDark, width: 4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Antar ke alamat',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  const Spacer(),
                  const Text(
                    '20–30 menit',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              jarak == null
                  ? 'Pilih koordinat lokasi pelanggan terlebih dahulu.'
                  : 'Jarak toko ke pelanggan: ${jarak.toStringAsFixed(2)} km',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),

            // Section: Pembayaran
            const Text(
              'Pembayaran',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 10),
            Column(
              children: [
                RadioListTile<String>(
                  title: const Text('Tunai', style: TextStyle(fontSize: 14, color: AppColors.textDark)),
                  value: 'tunai',
                  groupValue: _selectedPaymentMethod,
                  onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                ),
                RadioListTile<String>(
                  title: const Text('QRIS', style: TextStyle(fontSize: 14, color: AppColors.textDark)),
                  subtitle: const Text(
                    'Scan dengan e‑wallet atau mobile banking',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  value: 'qris',
                  groupValue: _selectedPaymentMethod,
                  onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                ),
                RadioListTile<String>(
                  title: const Text('Transfer Bank', style: TextStyle(fontSize: 14, color: AppColors.textDark)),
                  value: 'transfer',
                  groupValue: _selectedPaymentMethod,
                  onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Ringkasan Pembayaran
            Container(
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
                    'Ringkasan pembayaran',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal (${cart.totalItemCount} item)',
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                      Text(
                        currencyFormatter.format(subtotal),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ongkir', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      Text(
                        currencyFormatter.format(ongkir),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Biaya layanan', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      Text(
                        currencyFormatter.format(biayaLayanan),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.border, width: 1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, -4)),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total pembayaran', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                Text(
                  currencyFormatter.format(totalPembayaran),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: CustomButton(
                text: 'Buat pesanan →',
                isLoading: _isSubmitting,
                onPressed: cart.items.isNotEmpty &&
                        _customerLatitude != null &&
                        _customerLongitude != null
                    ? _submitOrder
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemCard({required CartItemModel item}) {
    final cart = CartService();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: (item.menu.imageUrl != null && item.menu.imageUrl!.isNotEmpty)
                  ? Image.network(
                      ApiConstants.getImageUrl(item.menu.imageUrl!),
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
                  item.menu.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.quantity} × ${currencyFormatter.format(item.menu.price)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  currencyFormatter.format(item.subtotal),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => cart.decrementItem(item.menu.id)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chipInactive,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '–',
                    style: TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${item.quantity}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => cart.incrementItem(item.menu.id)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chipInactive,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '+',
                    style: TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}