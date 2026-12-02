const express = require('express');
const cors = require('cors');
const path = require('path');
const morgan = require('morgan');
require('dotenv').config();

const { testConnection } = require('./config/database');
const errorHandler = require('./middleware/errorHandler');

// Import Routes
const authRoutes = require('./routes/authRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const menuRoutes = require('./routes/menuRoutes');
const orderRoutes = require('./routes/orderRoutes');
const statsRoutes = require('./routes/statsRoutes');

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware Global
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(morgan('dev'));

// Sajikan folder uploads untuk file gambar statis
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Root Endpoint Health Check
app.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    name: 'Gubuk Food API',
    description: 'REST API untuk Aplikasi Operasional UMKM Kuliner Gubuk Food',
    version: '1.0.0',
    status: 'Server Aktif dan Berjalan Lancar 🚀',
    endpoints: {
      auth: '/api/auth',
      categories: '/api/categories',
      menus: '/api/menus',
      orders: '/api/orders',
      stats: '/api/stats',
      uploads: '/uploads'
    }
  });
});

// Daftarkan Routes API
app.use('/api/auth', authRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/menus', menuRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/stats', statsRoutes);

// 404 Route Handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Rute '${req.originalUrl}' tidak ditemukan pada server Gubuk Food.`
  });
});

// Error Handling Middleware
app.use(errorHandler);

// Jalankan Server saat lokal (di Vercel dijalankan sebagai Serverless Function)
if (!process.env.VERCEL) {
  app.listen(PORT, async () => {
    console.log(`====================================================`);
    console.log(`🍢 Gubuk Food REST API berjalan di http://localhost:${PORT}`);
    console.log(`====================================================`);
    await testConnection();
  });
}

module.exports = app;
