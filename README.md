# 🍢 Gubuk Food - Aplikasi UMKM Kuliner

Proyek Uji Level Kompetensi Keahlian Rekayasa Perangkat Lunak (SMK Taruna Bhakti)  
**Tahun Pelajaran 2026/2027**  
Tema Proyek: **Aplikasi Digital UMKM Kuliner (Gubuk Food)**  
Stack: **MySQL + Express.js (Node.js REST API) + Flutter Mobile**

---

## 📁 Struktur Direktori Proyek

Proyek ini telah dipisahkan menjadi 3 direktori independen:

```
ulangan_ats_umkm/
│
├── 🗄️ database/               <- Berkas Basis Data MySQL (Terpisah)
│   ├── gubuk_food_db.sql     <- Dump DDL & DML (Siap import di phpMyAdmin / MySQL CLI)
│   ├── schema.sql            <- Skema struktur tabel, Primary Key & Foreign Key
│   └── README.md             <- Panduan import & ERD relasi tabel
│
├── ⚙️ backend/                <- REST API (Node.js & Express.js)
│   ├── config/
│   │   └── database.js       <- Koneksi MySQL pool via dotenv
│   ├── controllers/          <- Logika CRUD, Auth, Pesanan, & Statistik
│   │   ├── authController.js
│   │   ├── categoryController.js
│   │   ├── menuController.js
│   │   ├── orderController.js
│   │   └── statsController.js
│   ├── middleware/           <- JWT Auth, Role Checker, Multer Upload, Error Handler
│   ├── routes/               <- Rute HTTP (GET, POST, PUT, DELETE)
│   ├── scripts/
│   │   └── seed.js           <- Script otomatis membuat database & seed data awal
│   ├── uploads/menus/        <- Tempat penyimpanan gambar menu kuliner
│   ├── .env                  <- Konfigurasi port, DB, dan JWT secret
│   └── server.js             <- Entry point server Express.js
│
└── 📱 frontend/               <- Aplikasi Mobile (Flutter)
    ├── lib/
    │   ├── constants/        <- AppColors (Terracotta palette) & ApiConstants
    │   ├── models/           <- User, Menu, Category, Order, Cart, Stats
    │   ├── services/         <- ApiService, AuthService, CartService
    │   ├── widgets/          <- CustomButton, TextField, StatusBadge, Dialog
    │   └── screens/
    │       ├── customer/     <- 01. Login, 02. Register, 03. Home/Catalog, 04. Checkout
    │       └── admin/        <- 05. Dashboard, 06. Kelola Menu, 07. Tambah Menu, 
    │                            08. Edit Menu, 09. Hapus Modal, 10. Login Admin, 
    │                            11. Register Admin, 12. Pesanan Masuk, 
    │                            13. Detail Pesanan, 14. Pelanggan
    └── pubspec.yaml          <- Dependensi (http, shared_preferences, intl, image_picker)
```

---

## 🚀 Panduan Menjalankan Aplikasi

### 1. Persiapan Basis Data (MySQL)
1. Nyalakan layanan **MySQL** (misalnya melalui XAMPP atau Laragon).
2. Buka **phpMyAdmin** (`http://localhost/phpmyadmin`).
3. Pilih menu **Import**, lalu pilih berkas:
   ```
   database/gubuk_food_db.sql
   ```
4. Klik **Kirim / Import**. Database `gubuk_food_db` beserta tabel dan data pengujian akan otomatis dibuat.

*Atau via terminal:*
```bash
mysql -u root -p < database/gubuk_food_db.sql
```

---

### 2. Menjalankan Backend (REST API)
1. Buka terminal pada folder `backend`:
   ```bash
   cd backend
   ```
2. Jalankan server:
   ```bash
   npm start
   ```
3. Server berjalan di **`http://localhost:5000`**.  
   *(Jika belum melakukan import SQL, Anda juga bisa menjalankan `npm run seed` untuk generate otomatis)*.

---

### 3. Menjalankan Aplikasi Mobile (Flutter)
1. Buka terminal baru pada folder `frontend`:
   ```bash
   cd frontend
   ```
2. Jalankan aplikasi pada emulator atau perangkat:
   ```bash
   flutter run
   ```
   *(Pilih perangkat: Android Emulator, Chrome/Web, atau Windows Desktop)*.

---

## 🔑 Akun Pengujian untuk Penguji / Guru

| Role Pengguna | Email | Kata Sandi | Fitur yang Diuji |
| :--- | :--- | :--- | :--- |
| **Administrator** | `admin@gubukfood.com` | `admin123` | Dashboard ringkasan usaha, kelola menu (CRUD & Upload Gambar), proses status pesanan masuk, daftar pelanggan |
| **Pelanggan** | `budi@gmail.com` | `customer123` | Jelajah katalog menu, filter kategori, tambah keranjang, ubah alamat, checkout pesanan |
| **Registrasi Baru** | Bebas | Bebas | Pelanggan dapat mendaftar langsung; Admin mendaftar dengan kode verifikasi: `GUBUK_ADMIN_2026` |

---

## 📋 Kesesuaian dengan 14 Desain Mockup

Aplikasi Flutter ini mengimplementasikan 14 layar sesuai mockup:
1. **01 - Login**: Halaman masuk pelanggan dengan banner makanan & opsi masuk admin.
2. **02 - Register**: Form registrasi pelanggan lengkap dengan nomor WhatsApp & alamat.
3. **03 - Menu / Beranda**: Beranda pelanggan, sapaan nama, banner promo, filter kategori (Makanan, Minuman, Camilan), & tombol tambah keranjang (+).
4. **04 - Checkout**: Alamat pengiriman, pengubah qty stepper, opsi pengiriman, pembayaran (QRIS/Transfer/Tunai), & ringkasan subtotal.
5. **05 - Dashboard**: 4 kartu metrik (Pendapatan, Pesanan masuk, Menu aktif, Pelanggan) & daftar pesanan terbaru.
6. **06 - Kelola Menu**: Daftar menu aktif dengan tombol (+ Tambah Menu), pencarian, status ketersediaan, serta tombol aksi Edit dan Hapus.
7. **07 - Tambah Menu**: Upload gambar via galeri/kamera, input harga, kategori, stok, deskripsi, & switch ketersediaan.
8. **08 - Edit Menu**: Form pembaruan data menu dan pergantian foto menu.
9. **09 - Hapus Menu**: Modal konfirmasi dialog dengan peringatan dan tombol konfirmasi hapus.
10. **10 - Login Admin**: Halaman masuk khusus pengelola toko dengan slogan *"Kelola rasa. Tumbuhkan usaha."*
11. **11 - Register Admin**: Form pendaftaran admin dengan validasi kode rahasia (`GUBUK_ADMIN_2026`).
12. **12 - Pesanan Masuk**: Filter status (Semua, Baru, Diproses, Selesai) dengan tombol aksi cepat pemrosesan pesanan.
13. **13 - Detail Pesanan**: Rincian pemesan, kontak, item kuliner yang dipesan, catatan dapur, & total tagihan.
14. **14 - Pelanggan**: Metrik pelanggan aktif, pelanggan baru, dan daftar riwayat total pesanan serta nilai transaksi.
