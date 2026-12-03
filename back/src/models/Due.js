const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { DUE_STATUSES } = require('../config/constants');
const { need, str, oneOf } = require('./fields');

module.exports = sequelize.define('Due', {
  companyId: need(DataTypes.INTEGER),
  year: need(DataTypes.INTEGER),
  amount: {
    type: DataTypes.DECIMAL(14, 2),
    allowNull: false,
    defaultValue: 0,
    get() {
      return Number(this.getDataValue('amount') || 0);
    },
  },
  status: oneOf(DUE_STATUSES, 'unset'),
  reference: str(),
  paidDate: str(),
  dueDate: str(),
}, { indexes: [{ unique: true, name: 'dues_company_year_uq', fields: ['company_id', 'year'] }] });
