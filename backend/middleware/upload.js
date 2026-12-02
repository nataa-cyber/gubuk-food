const multer = require('multer');
const path = require('path');
const fs = require('fs');
const os = require('os');

// Pastikan folder uploads/menus ada (di Vercel gunakan os.tmpdir() karena filesystem aplikasi read-only)
const uploadDir = process.env.VERCEL
  ? path.join(os.tmpdir(), 'uploads', 'menus')
  : path.join(__dirname, '..', 'uploads', 'menus');

const ensureUploadDir = () => {
  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }
};

ensureUploadDir();

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    ensureUploadDir();
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, 'menu-' + uniqueSuffix + ext);
  }
});

const fileFilter = (req, file, cb) => {
  const allowed = ['image/jpeg', 'image/jpg', 'image/png', 'image/webp', 'application/octet-stream'];
  
  if (allowed.includes(file.mimetype) || 
      /\.(jpe?g|png|webp)$/i.test(file.originalname || '')) {
    return cb(null, true);
  }
  
  cb(new Error('Format file tidak didukung! Hanya gambar (JPG, JPEG, PNG, WEBP) yang diperbolehkan.'));
};
const upload = multer({
  storage: storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // Max 5MB
  fileFilter: fileFilter
});

module.exports = upload;
