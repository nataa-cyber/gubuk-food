import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../models/category_model.dart';
import '../../models/menu_model.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AdminEditMenuScreen extends StatefulWidget {
  final MenuModel menu;

  const AdminEditMenuScreen({super.key, required this.menu});

  @override
  State<AdminEditMenuScreen> createState() => _AdminEditMenuScreenState();
}

class _AdminEditMenuScreenState extends State<AdminEditMenuScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _descController;

  late int _selectedCategoryId;
  late bool _isActive;
  Uint8List? _imageBytes;
  String? _imageName;
  String? _newImagePath;
  bool _isLoading = false;

  List<CategoryModel> _categories = [
    CategoryModel(id: 1, name: 'Makanan', slug: 'makanan'),
    CategoryModel(id: 2, name: 'Minuman', slug: 'minuman'),
    CategoryModel(id: 3, name: 'Camilan', slug: 'camilan'),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.menu.name);
    _priceController = TextEditingController(text: widget.menu.price.toStringAsFixed(0));
    _stockController = TextEditingController(text: widget.menu.stock.toString());
    _descController = TextEditingController(text: widget.menu.description ?? '');
    _selectedCategoryId = widget.menu.categoryId;
    _isActive = widget.menu.isActive;
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final cats = await ApiService().getCategories();
    if (mounted && cats.isNotEmpty) {
      setState(() {
        _categories = cats;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = picked.name;
        _newImagePath = picked.path;
      });
    }
  }

  Future<void> _updateMenu() async {
    final name = _nameController.text.trim();
    final priceStr = _priceController.text.trim();
    final stockStr = _stockController.text.trim();
    final desc = _descController.text.trim();

    if (name.isEmpty || priceStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama menu dan harga wajib diisi!')),
      );
      return;
    }

    final price = double.tryParse(priceStr) ?? widget.menu.price;
    final stock = int.tryParse(stockStr) ?? widget.menu.stock;

    setState(() => _isLoading = true);

    final result = await ApiService().updateMenu(
      id: widget.menu.id,
      name: name,
      categoryId: _selectedCategoryId,
      price: price,
      stock: stock,
      description: desc,
      isActive: _isActive,
      imageBytes: _imageBytes,
      imageName: _imageName,
      imagePath: _newImagePath,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Menu berhasil diperbarui!'),
          backgroundColor: AppColors.statusCompletedText,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal memperbarui menu.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Edit menu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
            ),
            SizedBox(height: 1),
            Text(
              'Perbarui informasi menu di bawah ini.',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo Box with [📷 Ganti foto] (Mockup 08)
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_imageBytes != null)
                          Image.memory(_imageBytes!, fit: BoxFit.cover)
                        else if (widget.menu.imageUrl != null && widget.menu.imageUrl!.isNotEmpty)
                          Image.network(
                            ApiConstants.getImageUrl(widget.menu.imageUrl!),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Image.asset('assets/images/ayam_bakar.jpg', fit: BoxFit.cover),
                          )
                        else
                          Image.asset('assets/images/ayam_bakar.jpg', fit: BoxFit.cover),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 4),
                              ],
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.camera_alt_outlined, size: 14, color: AppColors.textDark),
                                SizedBox(width: 4),
                                Text('Ganti foto', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'JPG atau PNG. Maksimal 2 MB.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),

              // Nama menu *
              CustomTextField(
                label: 'Nama menu *',
                hint: 'Ayam bakar sambal',
                controller: _nameController,
              ),
              const SizedBox(height: 14),

              // Kategori *
              const Text(
                'Kategori *',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedCategoryId,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: _categories.map((c) {
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.name, style: const TextStyle(fontSize: 14, color: AppColors.textDark)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategoryId = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Harga (Rp) * & Stok (porsi) * (Mockup 08)
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Harga (Rp) *',
                      hint: '28.000',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Stok (porsi) *',
                      hint: '24',
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Deskripsi
              CustomTextField(
                label: 'Deskripsi',
                hint: 'Nasi hangat, ayam bakar & sambal khas.',
                controller: _descController,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Switch Ketersediaan (Mockup 08)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Tersedia untuk dipesan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        SizedBox(height: 2),
                        Text('Tampilkan menu kepada pelanggan', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                    Switch(
                      value: _isActive,
                      activeColor: const Color(0xFF228A44),
                      onChanged: (val) => setState(() => _isActive = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Buttons: [Batal] [Simpan perubahan] (Mockup 08)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF2ECE4),
                          foregroundColor: AppColors.textDark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Simpan perubahan',
                      isLoading: _isLoading,
                      onPressed: _updateMenu,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
