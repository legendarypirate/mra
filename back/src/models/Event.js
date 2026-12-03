const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { EVENT_CATEGORIES, EVENT_STATUSES } = require('../config/constants');
const { need, str, text, bool, oneOf } = require('./fields');

module.exports = sequelize.define('Event', {
  // Flutter-ийн хуучин id ('ev-sports' г.м). Seed-ийг давтан ажиллуулахад мөн хэрэгтэй.
  code: { type: DataTypes.STRING, allowNull: true },
  title: need(),
  subtitle: str(),
  category: oneOf(EVENT_CATEGORIES, 'other'),
  kind: str(),
  theme: str(),
  emoji: str(),
  date: str(),
  venue: str(),
  status: oneOf(EVENT_STATUSES, 'upcoming'),
  summary: text(),
  details: text(),
  requirements: text(),
  source: text(),
  image: str(),
  demo: bool(false),
  requiresDues: bool(false),
  sortOrder: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 },
}, { indexes: [{ unique: true, name: 'events_code_uq', fields: ['code'] }] });
