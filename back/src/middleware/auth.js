const { Admin, Company } = require('../models');
const { verifyToken } = require('../services/auth');
const { ApiError } = require('../services/errors');

async function load(req, Model, type) {
  const [scheme, token] = (req.headers.authorization || '').split(' ');
  if (scheme.toLowerCase() !== 'bearer' || !token) return null;
  const id = verifyToken(token, type);
  if (!id) return null;
  // Хүсэлт бүрт DB-ээс шалгана: идэвхгүй болгосон эрх шууд хаагдана
  const user = await Model.findByPk(id);
  return user?.active ? user : null;
}

async function requireAdmin(req, res, next) {
  req.admin = await load(req, Admin, 'admin');
  if (!req.admin) throw new ApiError(401, 'Админ эрхээр нэвтэрнэ үү.');
  next();
}

function requireSuperadmin(req, res, next) {
  if (req.admin.role !== 'superadmin') throw new ApiError(403, 'Зөвхөн супер админ энэ үйлдлийг хийнэ.');
  next();
}

async function requireCompany(req, res, next) {
  req.company = await load(req, Company, 'company');
  if (!req.company) throw new ApiError(401, 'HR эрхээр нэвтэрнэ үү.');
  next();
}

// Token байвал req.company тавина, байхгүй бол зочин хэвээр
async function optionalCompany(req, res, next) {
  req.company = await load(req, Company, 'company');
  next();
}

module.exports = { requireAdmin, requireSuperadmin, requireCompany, optionalCompany };
