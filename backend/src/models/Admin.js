const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { ADMIN_ROLES } = require('../config/constants');
const { need, bool, oneOf } = require('./fields');
const { usernameField, tokenVersionField, addPassword } = require('./account');

// Unique-г indexes дотор өгнө: column дээрх unique:true нь alter бүрт давхар constraint үүсгэдэг
const Admin = sequelize.define('Admin', {
  name: need(),
  username: usernameField(DataTypes),
  passwordHash: need(),
  role: oneOf(ADMIN_ROLES, 'staff'),
  active: bool(true),
  tokenVersion: tokenVersionField(DataTypes),
}, { indexes: [{ unique: true, name: 'admins_username_uq', fields: ['username'] }] });

addPassword(Admin);
module.exports = Admin;
