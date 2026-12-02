const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
require('dotenv').config();

async function runSeed() {
  console.log('🔄 Memulai proses migrasi dan seeding database Gubuk Food...');

  const host = process.env.DB_HOST || 'localhost';
  const port = parseInt(process.env.DB_PORT || '3306', 10);
  const user = process.env.DB_USER || 'root';
  const password = process.env.DB_PASSWORD || '';
  const dbName = process.env.DB_NAME || 'gubuk_food_db';
  const sslConfig =
    process.env.DB_SSL === 'true'
      ? {
          rejectUnauthorized: Boolean(process.env.DB_SSL_CA),
          ...(process.env.DB_SSL_CA
            ? { ca: process.env.DB_SSL_CA.replace(/\\n/g, '\n') }
            : {})
        }
      : undefined;

  let initialConn;
  try {
    initialConn = await mysql.createConnection({
      host,
      port,
      user,
      password,
      ...(sslConfig ? { ssl: sslConfig } : {})
    });
    await initialConn.query(`CREATE DATABASE IF NOT EXISTS \`${dbName}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`);
    console.log(`✅ Database '${dbName}' siap digunakan.`);
    await initialConn.end();
  } catch (err) {
    console.error('❌ Gagal membuat database:', err.message);
    process.exit(1);
  }

  const conn = await mysql.createConnection({
    host,
    port,
    user,
    password,
    database: dbName,
    ...(sslConfig ? { ssl: sslConfig } : {})
  });

  try {
    // 1. Roles table
    await conn.query(`
      CREATE TABLE IF NOT EXISTS \`roles\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`name\` VARCHAR(50) NOT NULL UNIQUE,
        \`description\` VARCHAR(255) NULL,
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      ) ENGINE=InnoDB;
    `);

    // 2. Users table
    await conn.query(`
      CREATE TABLE IF NOT EXISTS \`users\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`role_id\` INT NOT NULL,
        \`full_name\` VARCHAR(100) NOT NULL,
        \`email\` VARCHAR(100) NOT NULL UNIQUE,
        \`phone\` VARCHAR(20) NULL,
        \`password_hash\` VARCHAR(255) NOT NULL,
        \`address\` TEXT NULL,
        \`avatar\` VARCHAR(255) NULL,
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        \`updated_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        CONSTRAINT \`fk_users_role\` FOREIGN KEY (\`role_id\`) REFERENCES \`roles\` (\`id\`) ON DELETE RESTRICT
      ) ENGINE=InnoDB;
    `);

    // 3. Categories table
    await conn.query(`
      CREATE TABLE IF NOT EXISTS \`categories\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`name\` VARCHAR(50) NOT NULL UNIQUE,
        \`slug\` VARCHAR(50) NOT NULL UNIQUE,
        \`icon\` VARCHAR(50) DEFAULT 'food',
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      ) ENGINE=InnoDB;
    `);

    // 4. Menus table
    await conn.query(`
      CREATE TABLE IF NOT EXISTS \`menus\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`category_id\` INT NOT NULL,
        \`name\` VARCHAR(100) NOT NULL,
        \`price\` DECIMAL(10, 2) NOT NULL,
        \`stock\` INT NOT NULL DEFAULT 0,
        \`description\` TEXT NULL,
        \`image_url\` VARCHAR(255) NULL,
        \`is_active\` BOOLEAN DEFAULT TRUE,
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        \`updated_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        CONSTRAINT \`fk_menus_category\` FOREIGN KEY (\`category_id\`) REFERENCES \`categories\` (\`id\`) ON DELETE RESTRICT
      ) ENGINE=InnoDB;
    `);

    // 5. Orders table
    await conn.query(`
      CREATE TABLE IF NOT EXISTS \`orders\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`order_number\` VARCHAR(30) NOT NULL UNIQUE,
        \`user_id\` INT NOT NULL,
        \`customer_name\` VARCHAR(100) NOT NULL,
        \`customer_phone\` VARCHAR(20) NOT NULL,
        \`delivery_address\` TEXT NOT NULL,
        \`delivery_type\` ENUM('antar', 'ambil') NOT NULL DEFAULT 'antar',
        \`payment_method\` ENUM('qris', 'transfer', 'tunai') NOT NULL DEFAULT 'qris',
        \`status\` ENUM('baru', 'diproses', 'selesai', 'dibatalkan') NOT NULL DEFAULT 'baru',
        \`subtotal\` DECIMAL(10, 2) NOT NULL,
        \`delivery_fee\` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
        \`service_fee\` DECIMAL(10, 2) NOT NULL DEFAULT 2000.00,
        \`total_amount\` DECIMAL(10, 2) NOT NULL,
        \`notes\` TEXT NULL,
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        \`updated_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        CONSTRAINT \`fk_orders_user\` FOREIGN KEY (\`user_id\`) REFERENCES \`users\` (\`id\`) ON DELETE CASCADE
      ) ENGINE=InnoDB;
    `);

    // 6. Order items table
    await conn.query(`
      CREATE TABLE IF NOT EXISTS \`order_items\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`order_id\` INT NOT NULL,
        \`menu_id\` INT NULL,
        \`menu_name\` VARCHAR(100) NOT NULL,
        \`price\` DECIMAL(10, 2) NOT NULL,
        \`quantity\` INT NOT NULL,
        \`subtotal\` DECIMAL(10, 2) NOT NULL,
        CONSTRAINT \`fk_order_items_order\` FOREIGN KEY (\`order_id\`) REFERENCES \`orders\` (\`id\`) ON DELETE CASCADE,
        CONSTRAINT \`fk_order_items_menu\` FOREIGN KEY (\`menu_id\`) REFERENCES \`menus\` (\`id\`) ON DELETE SET NULL
      ) ENGINE=InnoDB;
    `);

    console.log('✅ Struktur tabel berhasil diverifikasi/dibuat.');

    // Seed Roles
    await conn.query(`
      INSERT INTO \`roles\` (\`id\`, \`name\`, \`description\`)
      VALUES 
        (1, 'admin', 'Administrator pengelola operasional dan menu Gubuk Food'),
        (2, 'customer', 'Pelanggan yang memesan menu makanan')
      ON DUPLICATE KEY UPDATE \`description\`=VALUES(\`description\`);
    `);

    // Seed Users
    const salt = await bcrypt.genSalt(10);
    const adminPass = await bcrypt.hash('admin123', salt);
    const customerPass = await bcrypt.hash('customer123', salt);

    await conn.query(`
      INSERT INTO \`users\` (\`id\`, \`role_id\`, \`full_name\`, \`email\`, \`phone\`, \`password_hash\`, \`address\`)
      VALUES 
        (1, 1, 'Mas Admin Gubuk', 'admin@gubukfood.id', '081234567890', ?, 'Kantor Gubuk Food Pusat'),
        (2, 2, 'Dinda Putri', 'dinda@gmail.com', '0812 3456 7890', ?, 'Jl. Melati No. 12, RT 03/RW 02, Sukamaju, Bandung, Jawa Barat'),
        (3, 2, 'Rizky Aditya', 'rizky@gmail.com', '0857 1122 3344', ?, 'Jl. Melati No. 45, Beji, Depok'),
        (4, 2, 'Sari Dewi', 'sari@gmail.com', '0813 7788 9900', ?, 'Jl. Margonda Raya No. 100, Pondok Cina'),
        (5, 2, 'Nadia Putri', 'nadia@gmail.com', '0821 6655 4433', ?, 'Jl. Juanda No. 88, Kemiri Muka')
      ON DUPLICATE KEY UPDATE \`full_name\`=VALUES(\`full_name\`), \`phone\`=VALUES(\`phone\`), \`address\`=VALUES(\`address\`);
    `, [adminPass, customerPass, customerPass, customerPass, customerPass]);

    // Seed Categories
    await conn.query(`
      INSERT INTO \`categories\` (\`id\`, \`name\`, \`slug\`, \`icon\`)
      VALUES 
        (1, 'Makanan', 'makanan', 'food'),
        (2, 'Minuman', 'minuman', 'drink'),
        (3, 'Camilan', 'camilan', 'snack')
      ON DUPLICATE KEY UPDATE \`name\`=VALUES(\`name\`), \`icon\`=VALUES(\`icon\`);
    `);

    // Seed Menus
    await conn.query(`
      INSERT INTO \`menus\` (\`id\`, \`category_id\`, \`name\`, \`price\`, \`stock\`, \`description\`, \`image_url\`, \`is_active\`)
      VALUES
        (1, 1, 'Ayam Bakar Sambal', 28000.00, 30, 'Ayam bakar bumbu manis gurih dengan sambal terasi khas Gubuk Food.', '/uploads/menus/ayam_bakar.jpg', TRUE),
        (2, 1, 'Nasi Goreng Spesial', 25000.00, 25, 'Nasi goreng kampung dengan suwiran ayam, telur mata sapi, dan kerupuk.', '/uploads/menus/nasi_goreng.jpg', TRUE),
        (3, 1, 'Mie Goreng Kampung', 22000.00, 20, 'Mie goreng bumbu tradisional gurih dengan sayuran segar dan telur.', '/uploads/menus/mie_goreng.jpg', TRUE),
        (4, 1, 'Ayam Geprek', 24000.00, 35, 'Ayam krispi gurih renyah digeprek dengan sambal bawang pedas nampol.', '/uploads/menus/ayam_geprek.jpg', TRUE),
        (5, 2, 'Es Teh Manis', 5000.00, 100, 'Teh melati wangi diseduh segar dengan gula tebu dan es batu dingin.', '/uploads/menus/es_teh.jpg', TRUE),
        (6, 2, 'Es Jeruk Peras', 7000.00, 50, 'Jeruk peras murni kaya vitamin C disajikan segar dan manis alami.', '/uploads/menus/es_jeruk.jpg', TRUE),
        (7, 3, 'Tempe Mendoan', 12000.00, 40, 'Tempe mendoan hangat renyah di luar lembut di dalam, lengkap dengan kecap rawit.', '/uploads/menus/mendoan.jpg', TRUE)
      ON DUPLICATE KEY UPDATE \`price\`=VALUES(\`price\`), \`stock\`=VALUES(\`stock\`), \`description\`=VALUES(\`description\`);
    `);

    // Seed Orders
    await conn.query(`
      INSERT INTO \`orders\` (\`id\`, \`order_number\`, \`user_id\`,\`customer_name\`, \`customer_phone\`, \`delivery_address\`, \`delivery_type\`, \`payment_method\`, \`status\`, \`subtotal\`, \`delivery_fee\`, \`service_fee\`, \`total_amount\`, \`notes\`)
      VALUES
        (1, 'GF-1024', 3, 'Dimas Fakhri', '081223344556', 'Jl. Melati No. 45, Beji, Depok', 'antar', 'qris', 'baru', 62000.00, 10000.00, 2000.00, 74000.00, 'Sambal dipisah ya mas, makasih.'),
        (2, 'GF-1023', 4, 'Ririn Saputri', '081399887766', 'Jl. Margonda Raya No. 100, Pondok Cina', 'antar', 'transfer', 'diproses', 25000.00, 5000.00, 2000.00, 32000.00, 'Tolong jangan terlalu pedas.'),
        (3, 'GF-1022', 5, 'Nadia Putri', '085711223344', 'Jl. Juanda No. 88, Kemiri Muka', 'ambil', 'tunai', 'selesai', 48000.00, 0.00, 2000.00, 50000.00, 'Diambil jam 13.00 WIB.')
      ON DUPLICATE KEY UPDATE \`status\`=VALUES(\`status\`), \`total_amount\`=VALUES(\`total_amount\`);
    `);

    // Seed Order Items
    await conn.query(`
      INSERT INTO \`order_items\` (\`id\`, \`order_id\`, \`menu_id\`, \`menu_name\`, \`price\`, \`quantity\`, \`subtotal\`)
      VALUES
        (1, 1, 1, 'Ayam Bakar Sambal', 28000.00, 2, 56000.00),
        (2, 1, 5, 'Es Teh Manis', 5000.00, 2, 10000.00),
        (3, 2, 2, 'Nasi Goreng Spesial', 25000.00, 1, 25000.00),
        (4, 3, 4, 'Ayam Geprek', 24000.00, 2, 48000.00)
      ON DUPLICATE KEY UPDATE \`subtotal\`=VALUES(\`subtotal\`);
    `);

    console.log('🎉 Seeding database berhasil!');
  } catch (error) {
    console.error('❌ Terjadi kesalahan saat seeding:', error);
  } finally {
    await conn.end();
  }
}

if (require.main === module) {
  runSeed();
}

module.exports = runSeed;
