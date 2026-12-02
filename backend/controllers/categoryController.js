const { pool } = require('../config/database');

// Ambil semua kategori menu beserta jumlah menu aktifnya
const getAllCategories = async (req, res, next) => {
  try {
    let [rows] = await pool.query(`
      SELECT c.id, c.name, c.slug, c.icon, COUNT(m.id) as total_menus
      FROM categories c
      LEFT JOIN menus m ON m.category_id = c.id AND m.is_active = TRUE
      GROUP BY c.id
      ORDER BY c.id ASC
    `);

    // Inisialisasi kategori dasar jika tabel categories masih kosong
    if (rows.length === 0) {
      await pool.query(`
        INSERT INTO categories (id, name, slug, icon) VALUES 
        (1, 'Makanan', 'makanan', 'food'),
        (2, 'Minuman', 'minuman', 'drink'),
        (3, 'Camilan', 'camilan', 'snack')
        ON DUPLICATE KEY UPDATE name=name
      `);

      [rows] = await pool.query(`
        SELECT c.id, c.name, c.slug, c.icon, COUNT(m.id) as total_menus
        FROM categories c
        LEFT JOIN menus m ON m.category_id = c.id AND m.is_active = TRUE
        GROUP BY c.id
        ORDER BY c.id ASC
      `);
    }

    return res.status(200).json({
      success: true,
      data: rows
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getAllCategories
};
