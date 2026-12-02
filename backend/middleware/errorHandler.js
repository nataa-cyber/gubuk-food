const multer = require('multer');

const errorHandler = (err, req, res, next) => {
  console.error('⚠️ Terjadi Kesalahan:', err);

  if (err instanceof multer.MulterError) {
    if (err.code === 'LIMIT_FILE_SIZE') {
      return res.status(400).json({
        success: false,
        message: 'Ukuran file terlalu besar! Maksimal ukuran file adalah 5MB.'
      });
    }
    return res.status(400).json({
      success: false,
      message: `Kesalahan upload: ${err.message}`
    });
  }

  const statusCode = res.statusCode !== 200 ? res.statusCode : 500;
  res.status(statusCode).json({
    success: false,
    message: err.message || 'Terjadi kesalahan internal pada server.',
    stack: process.env.NODE_ENV === 'production' ? null : err.stack
  });
};

module.exports = errorHandler;
