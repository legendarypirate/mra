const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const { DUE_STATUSES, ANNUAL_FEE_MNT } = require('../config/constants');
const { nextDueFromPaid } = require('../services/dates');
const { need, str, oneOf } = require('./fields');

// Гишүүний жилийн татвар (MembershipDue). Компани + он тутамд нэг мөр.
const Due = sequelize.define('Due', {
  companyId: need(DataTypes.INTEGER),
  year: need(DataTypes.INTEGER),
  amount: {
    type: DataTypes.DECIMAL(14, 2),
    allowNull: false,
    defaultValue: ANNUAL_FEE_MNT,
    get() {
      return Number(this.getDataValue('amount') || 0);
    },
  },
  status: oneOf(DUE_STATUSES, 'unset'),
  reference: str(),
  paidDate: str(),
  dueDate: str(),
}, { indexes: [{ unique: true, name: 'dues_company_year_uq', fields: ['company_id', 'year'] }] });

// Төлсөн бол дараагийн төлөх хугацааг үргэлж төлсөн өдрөөс тооцно (HTML-ийн duesForm шиг).
// Аль замаар хадгалсан ч (админ засвар, баримт батлах) ижил ажиллана.
Due.beforeSave((due) => {
  if (due.status === 'paid') {
    const next = nextDueFromPaid(due.paidDate);
    if (next) due.dueDate = next;
  }
});

module.exports = Due;
