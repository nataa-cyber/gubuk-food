
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/menu_model.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../services/cart_service.dart';

class MenuDetailScreen extends StatelessWidget {
  final MenuModel menu;

  const MenuDetailScreen({
    super.key,
    required this.menu,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    final description = menu.description?.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.textDark,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Makanan',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto makanan
            SizedBox(
              width: double.infinity,
              height: 280,
              child: menu.imageUrl != null &&
                      menu.imageUrl!.isNotEmpty
                  ? Image.network(
                      ApiConstants.getImageUrl(menu.imageUrl!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return _imageFallback();
                      },
                    )
                  : _imageFallback(),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama makanan
                  Text(
                    menu.name,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Harga
                  Text(
                    formatter.format(menu.price),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Kategori dan stok
                  Row(
                    children: [
                      _infoChip(
                        Icons.restaurant,
                        menu.categoryName,
                      ),
                      const SizedBox(width: 10),
                      _infoChip(
                        Icons.inventory_2_outlined,
                        'Stok: ${menu.stock}',
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Deskripsi Makanan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    description != null && description.isNotEmpty
                        ? description
                        : 'Belum ada deskripsi untuk makanan ini.',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: AppColors.textMuted,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Ketersediaan
                  Row(
                    children: [
                      Icon(
                        menu.isActive && menu.stock > 0
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: menu.isActive && menu.stock > 0
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        menu.isActive && menu.stock > 0
                            ? 'Tersedia untuk dipesan'
                            : 'Menu sedang tidak tersedia',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Tombol keranjang
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: menu.isActive && menu.stock > 0
                          ? () {
                              CartService().addItem(menu);

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${menu.name} ditambahkan ke keranjang!',
                                  ),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: const Text(
                        'Tambah ke Keranjang',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFF2ECE4),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 65,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2ECE4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
