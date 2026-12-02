const express = require('express');
const router = express.Router();
const { getDashboardStats, getCustomers } = require('../controllers/statsController');
const { verifyToken, requireRole } = require('../middleware/auth');

// Hanya Admin
router.get('/dashboard', verifyToken, requireRole('admin'), getDashboardStats);
router.get('/customers', verifyToken, requireRole('admin'), getCustomers);

module.exports = router;
