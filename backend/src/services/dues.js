const { sequelize, Company, Due } = require('../models');
const { ANNUAL_FEE_MNT } = require('../config/constants');
const { bad, conflict } = require('./errors');
const { validPayDate } = require('./dates');

// fee(): мөр байхгүй бол хоосон 'unset' татвар
const emptyDue = (companyId, year) => ({
  id: null, companyId, year, amount: ANNUAL_FEE_MNT, status: 'unset', reference: '', paidDate: '', dueDate: '',
});

// Дүнгүй татвар 'paid' болвол цугласан дүн 0 ₮ гэж тоологдоно.
// Төлсөн огноогүй бол дараагийн төлөх хугацааг тооцож чадахгүй (HTML duesForm-ийн шалгалт).
function assertPayable(due) {
  if (due.status !== 'paid') return;
  if (!(due.amount > 0)) throw bad('Татварын дүн оруулаагүй байна. Дүнг оруулаад батална уу.');
  if (!validPayDate(due.paidDate)) throw bad('Төлсөн огноог оруулна уу.');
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

// Тухайн онд бүх компани: мөргүй компани 'unset' (ANNUAL_FEE_MNT) гэж гарна.
// where: Company-ийн шүүлтүүр (хайлт), status: татварын төлөвөөр шүүх
async function duesForYear(year, { where = {}, status } = {}) {
  const companies = await Company.findAll({
    where,
    include: [{ model: Due, as: 'dues', where: { year }, required: false }],
    order: [['id', 'ASC']],
  });
  return companies
    .map((c) => ({
      ...(c.dues[0]?.toJSON() ?? emptyDue(c.id, year)),
      company: { id: c.id, name: c.name, username: c.username, contact: c.contact, email: c.email, active: c.active },
    }))
    .filter((d) => !status || d.status === status);
}

module.exports = { emptyDue, changeDue, submitReceipt, reviewReceipt, duesForYear };
