const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { AUDIENCES } = require('../config/constants');
const { need, str, text, bool, oneOf } = require('./fields');

module.exports = sequelize.define('Notice', {
  code: { type: DataTypes.STRING, allowNull: true }, // seed-ийн түлхүүр ('no1')
  title: need(),
  body: text(),
  date: str(),
  audience: oneOf(AUDIENCES, 'public'),
  official: bool(false),
  published: bool(true),
}, { indexes: [{ unique: true, name: 'notices_code_uq', fields: ['code'] }] });
