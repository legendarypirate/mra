const { sequelize, Company, Due } = require('../models');
const { bad, conflict } = require('./errors');

// fee(): мөр байхгүй бол хоосон 'unset' татвар
const emptyDue = (companyId, year) => ({
  id: null, companyId, year, amount: 0, status: 'unset', reference: '', paidDate: '', dueDate: '',
});

// Дүнгүй татвар 'paid' болвол цугласан дүн 0 ₮ гэж тоологдоно
function assertPayable(due) {
  if (due.status === 'paid' && !(due.amount > 0)) {
    throw bad('Татварын дүн оруулаагүй байна. Дүнг оруулаад батална уу.');
  }
}

// Компани + жилийн татварыг түгжиж өөрчилнө (байхгүй бол үүсгэнэ)
const changeDue = (companyId, year, apply) => sequelize.transaction(async (transaction) => {
  await Company.findByPk(companyId, { lock: transaction.LOCK.UPDATE, transaction });
  const due = await Due.findOne({ where: { companyId, year }, transaction }) || Due.build({ companyId, year });
  apply(due);
  assertPayable(due);
  return due.save({ transaction });
});

const submitReceipt = (companyId, year, data) => changeDue(companyId, year, (due) => {
  if (due.status === 'paid') throw conflict('Энэ оны татвар аль хэдийн баталгаажсан байна.');
  due.set({ ...data, status: 'pending' });
});

// amount: админ батлахдаа оруулсан дүн (заавал биш)
const reviewReceipt = (due, approve, amount) => changeDue(due.companyId, due.year, (row) => {
  if (row.status !== 'pending') throw conflict('Зөвхөн хянагдаж буй баримтыг батлах эсвэл татгалзах боломжтой.');
  row.set(approve ? { status: 'paid', ...(amount !== undefined && { amount }) } : { status: 'unpaid', paidDate: '' });
});

module.exports = { emptyDue, changeDue, submitReceipt, reviewReceipt };
