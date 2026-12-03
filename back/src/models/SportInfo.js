const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { SPORT_KINDS, EVENT_STATUSES } = require('../config/constants');
const { need, str, oneOf } = require('./fields');

module.exports = sequelize.define('SportInfo', {
  sportKind: oneOf(SPORT_KINDS),
  year: need(DataTypes.INTEGER),
  status: oneOf(EVENT_STATUSES, 'completed'),
  date: str('Огноо зарлагдана'),
  venue: str('Байршил зарлагдана'),
}, {
  tableName: 'sport_infos',
  indexes: [{ unique: true, name: 'sport_infos_kind_year_uq', fields: ['sport_kind', 'year'] }],
});
