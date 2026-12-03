const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { SPORT_KINDS, MATCH_STAGES } = require('../config/constants');
const { need, str, oneOf } = require('./fields');

const score = () => ({ type: DataTypes.DOUBLE, allowNull: false, defaultValue: 0 });

module.exports = sequelize.define('SportMatch', {
  sportKind: oneOf(SPORT_KINDS),
  year: need(DataTypes.INTEGER),
  stage: oneOf(MATCH_STAGES, 'zones'),
  zone: str('A'),
  teamA: str(),
  teamB: str(),
  scoreA: score(),
  scoreB: score(),
  when: str(),
}, { indexes: [{ name: 'sport_matches_kind_year_idx', fields: ['sport_kind', 'year'] }] });
