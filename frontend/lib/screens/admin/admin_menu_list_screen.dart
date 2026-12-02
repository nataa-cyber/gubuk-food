import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../models/menu_model.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/delete_confirmation_dialog.dart';
import 'admin_add_menu_screen.dart';
import 'admin_edit_menu_screen.dart';

class AdminMenuListScreen extends StatefulWidget {
  const AdminMenuListScreen({super.key});

  @override
  State<AdminMenuListScreen> createState() => _AdminMenuListScreenState();
}

class _AdminMenuListScreenState extends State<AdminMenuListScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
  final _searchController = TextEditingController();

  List<MenuModel> _menus = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMenus() async {
    setState(() => _isLoading = true);
    final menus = await ApiService().getMenus(
      query: _searchQuery.isNotEmpty ? _searchQuery : null,
    );

    if (mounted) {
      setState(() {
        _menus = menus;
        _isLoading = false;
      });
    }
  }

  void _confirmDelete(MenuModel menu) {
    DeleteConfirmationDialog.show(
      context,
      title: 'Hapus menu ini?',
      message: '"${menu.name}" akan dihapus dari daftar menu. Tindakan ini tidak dapat dibatalkan.',
      onConfirm: () async {
        final result = await ApiService().deleteMenu(menu.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Menu berhasil dihapus'),
              backgroundColor: AppColors.statusCompletedText,
            ),
          );
          _loadMenus();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadMenus,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Mockup 06)
                const Text(
                  'Manage A Business',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Culinary Menu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_menus.length} menu • ${_menus.where((m) => m.stock <= 5).length} Stock Running Low',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),

                // Button: + Tambah menu (Mockup 06)
                CustomButton(
                  text: '+ Add menu',
                  onPressed: () async {
                    final added = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const AdminAddMenuScreen()),
                    );
                    if (added == true) {
                      _loadMenus();
                    }
                  },
                ),
                const SizedBox(height: 14),

                // Search Bar: "Cari nama menu..."
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (val) {
                      setState(() => _searchQuery = val);
                      _loadMenus();
                    },
                    decoration: InputDecoration(
                      hintText: 'Search Menu Name',
                      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
                      prefixIcon: const Icon(Icons.search, color: AppColors.textLight, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                                _loadMenus();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Subheader row: Semua menu | Makanan & minuman (Mockup 06)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'All Menu',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'Food & Drink',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // List of Menu Cards (Mockup 06)
                if (_isLoading)
                  const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AppColors.primary)))
                else if (_menus.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: const [
                        Icon(Icons.restaurant_menu_outlined, size: 54, color: AppColors.textLight),
                        SizedBox(height: 12),
                        Text(
                          'No Culinary Menu Available Yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Toko kamu masih baru. Klik tombol "+ Tambah menu" di atas untuk menambahkan menu pertamamu!',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _menus.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final menu = _menus[index];
                      return _buildMenuRow(menu);
                    },
                  ),
                const SizedBox(height: 16),

                // Footer counter (Mockup 06)
                Center(
                  child: Text(
                    'Showing ${_menus.length} Culinary Menu',
                    style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuRow(MenuModel menu) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 58,
              height: 58,
              child: _buildMenuThumbnail(menu.imageUrl),
            ),
          ),
          const SizedBox(width: 12),
          // Info Menu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        menu.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ),
                    Text(
                      'Stok: ${menu.stock} porsi',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  currencyFormatter.format(menu.price),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
                const SizedBox(height: 8),
                // Actions: Edit (left) Hapus (right) (Mockup 06)
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final updated = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(builder: (_) => AdminEditMenuScreen(menu: menu)),
                        );
                        if (updated == true) {
                          _loadMenus();
                        }
                      },
                      child: Row(
                        children: const [
                          Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
                          SizedBox(width: 4),
                          Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    GestureDetector(
                      onTap: () => _confirmDelete(menu),
                      child: Row(
                        children: const [
                          Icon(Icons.delete_outline, size: 14, color: Color(0xFFCC4E24)),
                          SizedBox(width: 4),
                          Text('Delete', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFCC4E24))),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuThumbnail(String? path) {
    if (path != null && path.isNotEmpty) {
      final fullUrl = ApiConstants.getImageUrl(path);
      return Image.network(fullUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallbackImage(path));
    }
    return Image.asset('assets/images/ayam_bakar.jpg', fit: BoxFit.cover);
  }

  Widget _fallbackImage(String path) {
    final clean = path.split('/').last;
    return Image.asset(
      'assets/images/$clean',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: AppColors.primaryLight),
    );
  }
}
