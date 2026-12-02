import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/app_colors.dart';
import '../../models/category_model.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AdminAddMenuScreen extends StatefulWidget {
  const AdminAddMenuScreen({super.key});

  @override
  State<AdminAddMenuScreen> createState() => _AdminAddMenuScreenState();
}

class _AdminAddMenuScreenState extends State<AdminAddMenuScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();

  int _selectedCategoryId = 1;
  bool _isActive = true;
  Uint8List? _imageBytes;
  String? _imageName;
  String? _selectedImagePath;
  bool _isLoading = false;

  List<CategoryModel> _categories = [
    CategoryModel(id: 1, name: 'Makanan', slug: 'makanan'),
    CategoryModel(id: 2, name: 'Minuman', slug: 'minuman'),
    CategoryModel(id: 3, name: 'Camilan', slug: 'camilan'),
  ];

  @override
  void initState() {
    super.initState();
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
        _selectedCategoryId = cats.first.id;
      });
    }
  }

  Future<void> _pickImage() async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 85,
  );
  
  if (picked != null) {
    final bytes = await picked.readAsBytes();
    
    // Pastikan nama file punya ekstensi
    String fileName = picked.name;
    if (!fileName.toLowerCase().endsWith('.jpg') &&
        !fileName.toLowerCase().endsWith('.jpeg') &&
        !fileName.toLowerCase().endsWith('.png') &&
        !fileName.toLowerCase().endsWith('.webp')) {
      fileName = '${fileName}.jpg'; // paksa jadi .jpg
    }

    setState(() {
      _imageBytes = bytes;
      _imageName = fileName;
      _selectedImagePath = picked.path;
    });
  }
}

  Future<void> _saveMenu() async {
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

    final price = double.tryParse(priceStr) ?? 0.0;
    final stock = int.tryParse(stockStr) ?? 0;

    setState(() => _isLoading = true);

    final result = await ApiService().createMenu(
      name: name,
      categoryId: _selectedCategoryId,
      price: price,
      stock: stock,
      description: desc,
      isActive: _isActive,
      imageBytes: _imageBytes,
      imageName: _imageName,
      imagePath: _selectedImagePath,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Menu berhasil disimpan!'),
          backgroundColor: AppColors.statusCompletedText,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal menambah menu.'),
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
              'Tambah menu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
            ),
            SizedBox(height: 1),
            Text(
              'Lengkapi menu baru untuk pelangganmu.',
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
              // Photo Box with [📷 Ganti foto] (Mockup 07)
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
                        else
                          Container(
                            color: const Color(0xFFF7F3ED),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.add_photo_alternate_outlined, size: 44, color: AppColors.primary),
                                  SizedBox(height: 8),
                                  Text('Pilih foto menu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                          ),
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
                hint: 'Ayam bakar madu',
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

              // Harga (Rp) * & Stok (porsi) * (Mockup 07)
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Harga (Rp) *',
                      hint: '30.000',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Stok (porsi) *',
                      hint: '20',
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
                hint: 'Ayam bakar bumbu madu, nasi hangat, sambal dan lalapan segar.',
                controller: _descController,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Switch Ketersediaan (Mockup 07)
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

              // Buttons: [Batal] [Tambah menu] (Mockup 07)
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
                      text: 'Tambah menu',
                      isLoading: _isLoading,
                      onPressed: _saveMenu,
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
