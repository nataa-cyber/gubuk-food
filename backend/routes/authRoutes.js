const express = require('express');
const router = express.Router();
const { register, registerAdmin, login, getProfile } = require('../controllers/authController');
const { verifyToken } = require('../middleware/auth');

router.post('/register', register);
router.post('/register-admin', registerAdmin);
router.post('/login', login);
router.get('/profile', verifyToken, getProfile);

module.exports = router;
