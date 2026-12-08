const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { REG_STATUSES, SPORT_KINDS } = require('../config/constants');
const { need, str, text, oneOf } = require('./fields');

module.exports = sequelize.define('Registration', {
  eventId: need(DataTypes.INTEGER),
  companyId: need(DataTypes.INTEGER),
  status: oneOf(REG_STATUSES, 'pending'),
  teamName: str(),
  gender: str(),
  captain: str(),
  phone: str(),
  note: text(),
  players: { type: DataTypes.JSONB, allowNull: false, defaultValue: [] },
  sportKind: { type: DataTypes.STRING, allowNull: true, validate: { isIn: [SPORT_KINDS] } },
  sportYear: { type: DataTypes.INTEGER, allowNull: true },
  adminNote: text(),
}, {
  indexes: [
    { name: 'registrations_event_idx', fields: ['event_id'] },
    { name: 'registrations_company_idx', fields: ['company_id'] },
    { name: 'registrations_status_idx', fields: ['status'] },
  ],
});
