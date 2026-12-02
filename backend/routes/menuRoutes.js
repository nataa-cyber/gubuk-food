const express = require('express');
const router = express.Router();
const {
  getAllMenus,
  getMenuById,
  createMenu,
  updateMenu,
  deleteMenu
} = require('../controllers/menuController');
const { verifyToken, requireRole } = require('../middleware/auth');
const upload = require('../middleware/upload');

// Publik / Pelanggan & Admin
router.get('/', getAllMenus);
router.get('/:id', getMenuById);

// Khusus Admin
router.post('/', verifyToken, requireRole('admin'), upload.single('image'), createMenu);
router.put('/:id', verifyToken, requireRole('admin'), upload.single('image'), updateMenu);
router.delete('/:id', verifyToken, requireRole('admin'), deleteMenu);

module.exports = router;
