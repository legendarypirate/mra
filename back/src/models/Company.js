const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { need, str, bool } = require('./fields');
const { usernameField, addPassword } = require('./account');

const Company = sequelize.define('Company', {
  name: need(),
  username: usernameField(DataTypes),
  passwordHash: need(),
  contact: str(),
  email: str(),
  active: bool(true),
}, { indexes: [{ unique: true, name: 'companies_username_uq', fields: ['username'] }] });

addPassword(Company);
module.exports = Company;
