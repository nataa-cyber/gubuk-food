const express = require('express');
const router = express.Router();
const {
  createOrder,
  getAllOrders,
  getOrderById,
  updateOrderStatus
} = require('../controllers/orderController');
const { verifyToken, requireRole } = require('../middleware/auth');

// Pelanggan & Admin (Memerlukan Login)
router.post('/', verifyToken, createOrder);
router.get('/', verifyToken, getAllOrders);
router.get('/:id', verifyToken, getOrderById);

// Khusus Admin
router.put('/:id/status', verifyToken, requireRole('admin'), updateOrderStatus);

module.exports = router;
