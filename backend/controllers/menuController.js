const fs = require('fs');
const path = require('path');
const { pool } = require('../config/database');

// Helper untuk hapus file gambar jika diganti atau dihapus
const removeFile = (filePath) => {
  if (!filePath) return;
  const relativePath = filePath.startsWith('/') ? filePath.slice(1) : filePath;
  const fullPath = path.join(__dirname, '..', relativePath);
  if (fs.existsSync(fullPath)) {
    try {
      fs.unlinkSync(fullPath);
    } catch (e) {
      console.error('Gagal menghapus file lama:', e.message);
    }
  }
};

// 1. Ambil semua menu (Bisa diakses publik, pelanggan, maupun admin)
const getAllMenus = async (req, res, next) => {
  try {
    const { category_id, q, is_active } = req.query;

    let query = `
      SELECT m.id, m.category_id, c.name as category_name, m.name, m.price, 
             m.stock, m.description, m.image_url, m.is_active, m.created_at, m.updated_at
      FROM menus m
      JOIN categories c ON m.category_id = c.id
      WHERE 1=1
    `;
    const params = [];

    if (category_id) {
      query += ` AND m.category_id = ?`;
      params.push(category_id);
    }

    if (q) {
      query += ` AND (m.name LIKE ? OR m.description LIKE ?)`;
      params.push(`%${q}%`, `%${q}%`);
    }

    // Default untuk user biasa hanya tampilkan yang aktif
    if (is_active !== undefined) {
      query += ` AND m.is_active = ?`;
      params.push(is_active === 'true' || is_active === '1');
    }

    query += ` ORDER BY m.id DESC`;

    const [rows] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      total: rows.length,
      data: rows
    });
  } catch (error) {
    next(error);
  }
};

// 2. Ambil detail menu berdasarkan ID
const getMenuById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const [rows] = await pool.query(
      `SELECT m.id, m.category_id, c.name as category_name, m.name, m.price, 
              m.stock, m.description, m.image_url, m.is_active, m.created_at, m.updated_at
       FROM menus m
       JOIN categories c ON m.category_id = c.id
       WHERE m.id = ? LIMIT 1`,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Menu kuliner tidak ditemukan.'
      });
    }

    return res.status(200).json({
      success: true,
      data: rows[0]
    });
  } catch (error) {
    next(error);
  }
};

// 3. Tambah menu baru (Hanya Admin - Mendukung Upload Gambar)
const createMenu = async (req, res, next) => {
  try {
    const { category_id, name, price, stock, description, is_active } = req.body;

    if (!name || !price || !category_id) {
      if (req.file) removeFile(`uploads/menus/${req.file.filename}`);
      return res.status(400).json({
        success: false,
        message: 'Nama menu, kategori, dan harga wajib diisi.'
      });
    }

    let imageUrl = null;
    if (req.file) {
      imageUrl = `/uploads/menus/${req.file.filename}`;
    }

    const isActiveBool = is_active === 'false' || is_active === false || is_active === 0 ? false : true;
    const catId = parseInt(category_id, 10);

    // Pastikan kategori ada di tabel categories agar tidak melanggar foreign key
    const [catRows] = await pool.query('SELECT id FROM categories WHERE id = ?', [catId]);
    if (catRows.length === 0) {
      const catName = catId === 2 ? 'Minuman' : catId === 3 ? 'Camilan' : 'Makanan';
      await pool.query(
        'INSERT INTO categories (id, name, slug, icon) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE name=name',
        [catId, catName, catName.toLowerCase(), 'food']
      );
    }

    const [result] = await pool.query(
      `INSERT INTO menus (category_id, name, price, stock, description, image_url, is_active)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        catId,
        name,
        parseFloat(price),
        parseInt(stock || 0, 10),
        description || null,
        imageUrl,
        isActiveBool
      ]
    );

    const [newMenuRows] = await pool.query(
      `SELECT m.*, c.name as category_name 
       FROM menus m 
       JOIN categories c ON m.category_id = c.id 
       WHERE m.id = ?`,
      [result.insertId]
    );

    return res.status(201).json({
      success: true,
      message: 'Menu kuliner berhasil ditambahkan.',
      data: newMenuRows[0]
    });
  } catch (error) {
    if (req.file) removeFile(`uploads/menus/${req.file.filename}`);
    next(error);
  }
};

// 4. Perbarui menu (Hanya Admin)
const updateMenu = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { category_id, name, price, stock, description, is_active } = req.body;

    // Cek menu lama
    const [existing] = await pool.query('SELECT * FROM menus WHERE id = ?', [id]);
    if (existing.length === 0) {
      if (req.file) removeFile(`uploads/menus/${req.file.filename}`);
      return res.status(404).json({
        success: false,
        message: 'Menu kuliner tidak ditemukan.'
      });
    }

    const oldMenu = existing[0];
    let imageUrl = oldMenu.image_url;

    // Jika ada file gambar baru yang diupload
    if (req.file) {
      imageUrl = `/uploads/menus/${req.file.filename}`;
      // Hapus gambar lama jika ada dan bukan gambar bawaan sistem
      if (oldMenu.image_url && !oldMenu.image_url.includes('ayam_bakar.jpg')) {
        removeFile(oldMenu.image_url);
      }
    }

    const updatedCategory = category_id !== undefined ? parseInt(category_id, 10) : oldMenu.category_id;
    const updatedName = name !== undefined ? name : oldMenu.name;
    const updatedPrice = price !== undefined ? parseFloat(price) : oldMenu.price;
    const updatedStock = stock !== undefined ? parseInt(stock, 10) : oldMenu.stock;
    const updatedDesc = description !== undefined ? description : oldMenu.description;
    const updatedIsActive = is_active !== undefined ? (is_active === 'true' || is_active === true || is_active === 1) : oldMenu.is_active;

    await pool.query(
      `UPDATE menus 
       SET category_id = ?, name = ?, price = ?, stock = ?, description = ?, image_url = ?, is_active = ?
       WHERE id = ?`,
      [updatedCategory, updatedName, updatedPrice, updatedStock, updatedDesc, imageUrl, updatedIsActive, id]
    );

    const [updatedRows] = await pool.query(
      `SELECT m.*, c.name as category_name 
       FROM menus m 
       JOIN categories c ON m.category_id = c.id 
       WHERE m.id = ?`,
      [id]
    );

    return res.status(200).json({
      success: true,
      message: 'Menu kuliner berhasil diperbarui.',
      data: updatedRows[0]
    });
  } catch (error) {
    if (req.file) removeFile(`uploads/menus/${req.file.filename}`);
    next(error);
  }
};

// 5. Hapus menu (Hanya Admin)
const deleteMenu = async (req, res, next) => {
  try {
    const { id } = req.params;

    const [existing] = await pool.query('SELECT * FROM menus WHERE id = ?', [id]);
    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Menu kuliner tidak ditemukan.'
      });
    }

    const menu = existing[0];

    // Cek apakah menu terkait dengan order_items
    const [orderRefs] = await pool.query('SELECT id FROM order_items WHERE menu_id = ? LIMIT 1', [id]);
    if (orderRefs.length > 0) {
      // Jika sudah ada riwayat pesanan, lakukan soft-delete (nonaktifkan) agar riwayat pesanan tetap valid
      await pool.query('UPDATE menus SET is_active = FALSE WHERE id = ?', [id]);
      return res.status(200).json({
        success: true,
        message: 'Menu dinonaktifkan karena sudah memiliki riwayat pesanan.'
      });
    }

    // Jika belum pernah dipesan, hapus permanen
    await pool.query('DELETE FROM menus WHERE id = ?', [id]);

    // Hapus file gambar jika ada
    if (menu.image_url && !menu.image_url.includes('ayam_bakar.jpg')) {
      removeFile(menu.image_url);
    }

    return res.status(200).json({
      success: true,
      message: 'Menu kuliner berhasil dihapus secara permanen.'
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getAllMenus,
  getMenuById,
  createMenu,
  updateMenu,
  deleteMenu
};
