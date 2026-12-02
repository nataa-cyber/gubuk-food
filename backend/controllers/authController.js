const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('../config/database');

// Generate JWT Helper
const generateToken = (user) => {
  return jwt.sign(
    { id: user.id, email: user.email, role: user.role },
    process.env.JWT_SECRET || 'gubuk_food_secret_key_rpl_2026_super_secure',
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );
};

// 1. Register Pelanggan / Customer
const register = async (req, res, next) => {
  try {
    const { full_name, email, phone, password, address } = req.body;

    if (!full_name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama lengkap, email, dan kata sandi wajib diisi.'
      });
    }

    if (password.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Kata sandi minimal 6 karakter.'
      });
    }

    // Cek apakah email sudah terdaftar
    const [existing] = await pool.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Email sudah terdaftar. Silakan gunakan email lain atau masuk.'
      });
    }

    // Ambil ID role 'customer' (auto-insert jika belum ada)
    let [roleRows] = await pool.query("SELECT id FROM roles WHERE name = 'customer' LIMIT 1");
    let roleId;
    if (roleRows.length === 0) {
      await pool.query("INSERT INTO roles (id, name, description) VALUES (2, 'customer', 'Pelanggan') ON DUPLICATE KEY UPDATE name=name");
      roleId = 2;
    } else {
      roleId = roleRows[0].id;
    }

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(password, salt);

    // Simpan ke database
    const [result] = await pool.query(
      `INSERT INTO users (role_id, full_name, email, phone, password_hash, address) 
       VALUES (?, ?, ?, ?, ?, ?)`,
      [roleId, full_name, email, phone || null, passwordHash, address || null]
    );

    const newUser = {
      id: result.insertId,
      full_name,
      email,
      phone: phone || null,
      address: address || null,
      role: 'customer'
    };

    const token = generateToken(newUser);

    return res.status(201).json({
      success: true,
      message: 'Registrasi berhasil! Selamat datang di Gubuk Food.',
      data: {
        user: newUser,
        token
      }
    });
  } catch (error) {
    next(error);
  }
};

// 2. Register Admin (Khusus Pengelola)
const registerAdmin = async (req, res, next) => {
  try {
    const { full_name, email, phone, password, admin_key } = req.body;

    if (!full_name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama lengkap, email, dan kata sandi wajib diisi.'
      });
    }

    // Validasi kunci rahasia admin
    const expectedKey = process.env.ADMIN_SECRET_KEY || 'GUBUK_ADMIN_2026';
    if (admin_key !== expectedKey) {
      return res.status(403).json({
        success: false,
        message: 'Kode verifikasi admin tidak valid! Hubungi pengelola utama.'
      });
    }

    const [existing] = await pool.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Email admin sudah terdaftar.'
      });
    }

    let [roleRows] = await pool.query("SELECT id FROM roles WHERE name = 'admin' LIMIT 1");
    let roleId;
    if (roleRows.length === 0) {
      await pool.query("INSERT INTO roles (id, name, description) VALUES (1, 'admin', 'Administrator') ON DUPLICATE KEY UPDATE name=name");
      roleId = 1;
    } else {
      roleId = roleRows[0].id;
    }

    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(password, salt);

    const [result] = await pool.query(
      `INSERT INTO users (role_id, full_name, email, phone, password_hash, address) 
       VALUES (?, ?, ?, ?, ?, ?)`,
      [roleId, full_name, email, phone || null, passwordHash, 'Kantor Operasional Gubuk Food']
    );

    const newAdmin = {
      id: result.insertId,
      full_name,
      email,
      phone: phone || null,
      role: 'admin'
    };

    const token = generateToken(newAdmin);

    return res.status(201).json({
      success: true,
      message: 'Akun Admin berhasil didaftarkan.',
      data: {
        user: newAdmin,
        token
      }
    });
  } catch (error) {
    next(error);
  }
};

// 3. Login Pengguna (Admin & Customer)
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan kata sandi wajib diisi.'
      });
    }

    // Cari user beserta rolenya
    const [rows] = await pool.query(
      `SELECT u.id, u.full_name, u.email, u.phone, u.password_hash, u.address, u.avatar, r.name as role 
       FROM users u 
       JOIN roles r ON u.role_id = r.id 
       WHERE u.email = ? LIMIT 1`,
      [email]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau kata sandi tidak sesuai.'
      });
    }

    const user = rows[0];

    // Cocokkan password hash
    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau kata sandi tidak sesuai.'
      });
    }

    const token = generateToken(user);

    return res.status(200).json({
      success: true,
      message: 'Berhasil masuk ke Gubuk Food!',
      data: {
        user: {
          id: user.id,
          full_name: user.full_name,
          email: user.email,
          phone: user.phone,
          address: user.address,
          avatar: user.avatar,
          role: user.role
        },
        token
      }
    });
  } catch (error) {
    next(error);
  }
};

// 4. Profil Pengguna yang Sedang Login
const getProfile = async (req, res, next) => {
  try {
    return res.status(200).json({
      success: true,
      data: req.user
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  register,
  registerAdmin,
  login,
  getProfile
};
