const { pool } = require('../config/database');

// 1. Statistik Dashboard Admin (Screen 05)
const getDashboardStats = async (req, res, next) => {
  try {
    // 1. Total Pendapatan Hari Ini (atau total keseluruhan pesanan selesai)
    const [revenueRows] = await pool.query(`
      SELECT COALESCE(SUM(total_amount), 0) as total_revenue
      FROM orders
      WHERE status != 'dibatalkan'
    `);
    const totalRevenue = parseFloat(revenueRows[0].total_revenue) || 0;

    // 2. Total Pesanan
    const [orderCountRows] = await pool.query(`
      SELECT COUNT(id) as total_orders
      FROM orders
    `);
    const totalOrders = orderCountRows[0].total_orders || 0;

    // 3. Total Menu Aktif
    const [menuCountRows] = await pool.query(`
      SELECT COUNT(id) as total_active_menus
      FROM menus
      WHERE is_active = TRUE
    `);
    const totalActiveMenus = menuCountRows[0].total_active_menus || 0;

    // 4. Total Pelanggan
    const [customerCountRows] = await pool.query(`
      SELECT COUNT(u.id) as total_customers
      FROM users u
      JOIN roles r ON u.role_id = r.id
      WHERE r.name = 'customer'
    `);
    const totalCustomers = customerCountRows[0].total_customers || 0;

    // 5. Pesanan Terbaru (5 Terakhir)
    const [recentOrders] = await pool.query(`
      SELECT id, order_number, customer_name, customer_phone, status, total_amount, created_at
      FROM orders
      ORDER BY id DESC
      LIMIT 5
    `);

    return res.status(200).json({
      success: true,
      data: {
        total_revenue: totalRevenue,
        total_orders: totalOrders,
        total_active_menus: totalActiveMenus,
        total_customers: totalCustomers,
        recent_orders: recentOrders
      }
    });
  } catch (error) {
    next(error);
  }
};

// 2. Daftar Pelanggan untuk Admin (Screen 14)
const getCustomers = async (req, res, next) => {
  try {
    const { q } = req.query;

    let query = `
      SELECT u.id, u.full_name, u.email, u.phone, u.address, u.created_at,
             COUNT(o.id) as total_orders,
             COALESCE(SUM(o.total_amount), 0) as total_spent
      FROM users u
      JOIN roles r ON u.role_id = r.id
      LEFT JOIN orders o ON o.user_id = u.id AND o.status != 'dibatalkan'
      WHERE r.name = 'customer'
    `;
    const params = [];

    if (q) {
      query += ` AND (u.full_name LIKE ? OR u.email LIKE ? OR u.phone LIKE ?)`;
      params.push(`%${q}%`, `%${q}%`, `%${q}%`);
    }

    query += ` GROUP BY u.id ORDER BY total_orders DESC, u.id DESC`;

    const [rows] = await pool.query(query, params);

    return res.status(200).json({
      success: true,
      total_count: rows.length,
      new_customers_count: rows.length > 5 ? 5 : rows.length,
      data: rows
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getDashboardStats,
  getCustomers
};
