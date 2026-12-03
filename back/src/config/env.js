const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env'), quiet: true });

module.exports = {
  port: Number(process.env.PORT) || 4100,
  jwtSecret: process.env.JWT_SECRET,
  trustProxy: Number(process.env.TRUST_PROXY) || 0,
  seasonYear: Number(process.env.SEASON_YEAR) || 2026,
  uploadDir: path.join(__dirname, '../../uploads'),
};
