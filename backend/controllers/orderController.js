const { pool } = require('../config/database');

// Helper generator nomor pesanan
const generateOrderNumber = () => {
  const randomNum = Math.floor(1000 + Math.random() * 9000);
  return `GF-${randomNum}`;
};

// 1. Buat Pesanan Baru (Pelanggan / Checkout)
// Koordinat toko Gubuk Food
const STORE_LATITUDE = -6.415321516468766;
const STORE_LONGITUDE = 106.8585307629516;

// Hitung jarak (Haversine) dalam kilometer
function calculateDistance(lat1, lon1, lat2, lon2) {
  const earthRadius = 6371; // km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;

  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(lat1 * Math.PI / 180) *
      Math.cos(lat2 * Math.PI / 180) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return earthRadius * c;
}

// 1. Buat Pesanan Baru (Pelanggan / Checkout)
const createOrder = async (req, res, next) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();

    const userId = req.user.id;
    const {
      customer_name,
      customer_phone,
      delivery_address,
      delivery_type = 'antar',
      payment_method = 'qris',
      items, // array of { menu_id, quantity }
      notes,
      customer_latitude,
      customer_longitude
    } = req.body;

    if (!items || !Array.isArray(items) || items.length === 0) {
      await conn.rollback();
      return res.status(400).json({
        success: false,
        message: 'Keranjang belanja kosong. Pilih minimal satu menu.'
      });
    }

    if (!customer_name || !customer_phone || !delivery_address) {
      await conn.rollback();
      return res.status(400).json({
        success: false,
        message: 'Nama, nomor telepon, dan alamat pengiriman wajib diisi.'
      });
    }

    let subtotal = 0;
    const resolvedItems = [];

    // Validasi menu dan hitung subtotal
    for (const item of items) {
      const [menuRows] = await conn.query(
        'SELECT id, name, price, stock, is_active FROM menus WHERE id = ? FOR UPDATE',
        [item.menu_id]
      );

      if (menuRows.length === 0) {
        await conn.rollback();
        return res.status(404).json({
          success: false,
          message: `Menu dengan ID ${item.menu_id} tidak ditemukan.`
        });
      }

      const menu = menuRows[0];

      if (!menu.is_active) {
        await conn.rollback();
        return res.status(400).json({
          success: false,
          message: `Menu '${menu.name}' saat ini tidak aktif.`
        });
      }

      if (menu.stock < item.quantity) {
        await conn.rollback();
        return res.status(400).json({
          success: false,
          message: `Stok menu '${menu.name}' tidak mencukupi (Tersisa: ${menu.stock}).`
        });
      }

      const itemSubtotal = parseFloat(menu.price) * parseInt(item.quantity, 10);
      subtotal += itemSubtotal;

      resolvedItems.push({
        menu_id: menu.id,
        menu_name: menu.name,
        price: parseFloat(menu.price),
        quantity: parseInt(item.quantity, 10),
        subtotal: itemSubtotal
      });

      // Kurangi stok menu
      await conn.query('UPDATE menus SET stock = stock - ? WHERE id = ?', [item.quantity, menu.id]);
    }

    // ================== HITUNG ONGKIR BERDASARKAN JARAK ==================
    let deliveryFee = 0;
    let distanceKm = null;

    if (delivery_type === 'antar') {
      const lat = parseFloat(customer_latitude);
      const lon = parseFloat(customer_longitude);

      if (!isNaN(lat) && !isNaN(lon) && lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180) {
        distanceKm = calculateDistance(STORE_LATITUDE, STORE_LONGITUDE, lat, lon);

        // Gratis sampai 5 km. Di atas 5 km: Rp3.000 × jarak dibulatkan ke atas
        if (distanceKm > 5) {
          deliveryFee = Math.ceil(distanceKm) * 3000;
        } else {
          deliveryFee = 0;
        }
      } else {
        // Fallback kalau koordinat tidak valid / tidak dikirim
        deliveryFee = 10000; // atau 0, terserah lo
      }
    }

    const serviceFee = 2000.00;
    const totalAmount = subtotal + deliveryFee + serviceFee;
    const orderNumber = generateOrderNumber();

    // Simpan ke tabel orders
    const [orderResult] = await conn.query(
      `INSERT INTO orders (
        order_number, user_id, customer_name, customer_phone, delivery_address, 
        delivery_type, payment_method, status, subtotal, delivery_fee, service_fee, total_amount, notes
      ) VALUES (?, ?, ?, ?, ?, ?, ?, 'baru', ?, ?, ?, ?, ?)`,
      [
        orderNumber,
        userId,
        customer_name,
        customer_phone,
        delivery_address,
        delivery_type,
        payment_method,
        subtotal,
        deliveryFee,
        serviceFee,
        totalAmount,
        notes || null
      ]
    );

    const orderId = orderResult.insertId;

    // Simpan item-item ke tabel order_items
    for (const resolved of resolvedItems) {
      await conn.query(
        `INSERT INTO order_items (order_id, menu_id, menu_name, price, quantity, subtotal)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [orderId, resolved.menu_id, resolved.menu_name, resolved.price, resolved.quantity, resolved.subtotal]
      );
    }

    await conn.commit();

    return res.status(201).json({
      success: true,
      message: 'Pesanan berhasil dibuat!',
      data: {
        id: orderId,
        order_number: orderNumber,
        status: 'baru',
        subtotal,
        delivery_fee: deliveryFee,
        service_fee: serviceFee,
        total_amount: totalAmount,
        distance_km: distanceKm, // bonus info
        items: resolvedItems
      }
    });
  } catch (error) {
    await conn.rollback();
    next(error);
  } finally {
    conn.release();
  }
};

// 2. Ambil Daftar Pesanan (Admin melihat semua, Customer melihat miliknya)
const getAllOrders = async (req, res, next) => {
  try {
    const { status, limit = 50 } = req.query;
    const user = req.user;

    let query = `
      SELECT o.*, u.email as user_email
      FROM orders o
      JOIN users u ON o.user_id = u.id
      WHERE 1=1
    `;
    const params = [];

    // Jika bukan admin, hanya bisa melihat pesanannya sendiri
    if (user.role !== 'admin') {
      query += ` AND o.user_id = ?`;
      params.push(user.id);
    }

    if (status && status !== 'semua') {
      query += ` AND o.status = ?`;
      params.push(status);
    }

    query += ` ORDER BY o.id DESC LIMIT ?`;
    params.push(parseInt(limit, 10));

    const [orders] = await pool.query(query, params);

    // Ambil item ringkas untuk setiap order
    for (const order of orders) {
      const [items] = await pool.query(
        'SELECT id, menu_id, menu_name, price, quantity, subtotal FROM order_items WHERE order_id = ?',
        [order.id]
      );
      order.items = items;
    }

    return res.status(200).json({
      success: true,
      total: orders.length,
      data: orders
    });
  } catch (error) {
    next(error);
  }
};

// 3. Ambil Detail Pesanan
const getOrderById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    let query = `
      SELECT o.*, u.email as user_email
      FROM orders o
      JOIN users u ON o.user_id = u.id
      WHERE o.id = ? OR o.order_number = ?
    `;
    const params = [id, id];

    if (user.role !== 'admin') {
      query += ` AND o.user_id = ?`;
      params.push(user.id);
    }

    const [orders] = await pool.query(query, params);

    if (orders.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan.'
      });
    }

    const order = orders[0];

    const [items] = await pool.query(
      `SELECT oi.*, m.image_url 
       FROM order_items oi
       LEFT JOIN menus m ON oi.menu_id = m.id
       WHERE oi.order_id = ?`,
      [order.id]
    );

    order.items = items;

    return res.status(200).json({
      success: true,
      data: order
    });
  } catch (error) {
    next(error);
  }
};

// 4. Perbarui Status Pesanan (Hanya Admin)

const updateOrderStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validTransitions = {
      baru: ['diproses', 'dibatalkan'],
      diproses: ['dalam_pengiriman', 'dibatalkan'],
      dalam_pengiriman: ['selesai'],
      selesai: [],
      dibatalkan: []
    };

    if (!status || !Object.keys(validTransitions).includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Status tidak valid.'
      });
    }

    const [existing] = await pool.query(
      'SELECT * FROM orders WHERE id = ?',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan.'
      });
    }

    const currentStatus = existing[0].status;

    if (!validTransitions[currentStatus].includes(status)) {
      return res.status(400).json({
        success: false,
        message: `Pesanan tidak bisa diubah dari '${currentStatus}' menjadi '${status}'.`
      });
    }

    await pool.query(
      'UPDATE orders SET status = ? WHERE id = ?',
      [status, id]
    );

    return res.status(200).json({
      success: true,
      message: `Status pesanan #${existing[0].order_number} berhasil diubah menjadi '${status}'.`,
      data: {
        id: existing[0].id,
        order_number: existing[0].order_number,
        status: status
      }
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createOrder,
  getAllOrders,
  getOrderById,
  updateOrderStatus
};

