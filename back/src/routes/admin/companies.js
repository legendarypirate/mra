const router = require('express').Router();
const { Op } = require('sequelize');
const { Company, Due, Registration } = require('../../models');
const { DUE_STATUSES } = require('../../config/constants');
const { emptyDue, changeDue } = require('../../services/dues');
const { conflict } = require('../../services/errors');
const {
  validate, passwordRule, parseYear, queryEnum, searchWhere, paginate, findOr404,
} = require('../../services/validate');

const schema = {
  name: { label: 'Компанийн нэр', required: true },
  username: { label: 'Нэвтрэх нэр', type: 'username', required: true },
  contact: { label: 'Холбоо барих' },
  email: { label: 'И-мэйл', type: 'email' },
  active: { label: 'Идэвхтэй', type: 'bool' },
};

const dueSchema = {
  amount: { label: 'Дүн', type: 'number', min: 0, max: 999999999999 },
  status: { label: 'Төлөв', enum: DUE_STATUSES },
  reference: { label: 'Гүйлгээний утга' },
  paidDate: { label: 'Төлсөн огноо', type: 'date' },
  dueDate: { label: 'Төлөх хугацаа', type: 'date' },
};

const withDues = { include: [{ model: Due, as: 'dues' }], order: [[{ model: Due, as: 'dues' }, 'year', 'DESC']] };

router.get('/', async (req, res) => {
  const active = queryEnum(req, 'active', ['true', 'false']);
  res.json(await paginate(Company, req, {
    where: { ...searchWhere(req, ['name', 'username', 'contact', 'email']), ...(active && { active: active === 'true' }) },
    order: [['id', 'ASC']],
  }));
});

router.get('/:id', async (req, res) => {
  res.json(await findOr404(Company, req.params.id, withDues));
});

router.post('/', async (req, res) => {
  const { password, ...data } = validate(req.body, { ...schema, password: passwordRule });
  const company = Company.build(data);
  await company.setPassword(password);
  await company.save();
  res.status(201).json(company);
});

router.put('/:id', async (req, res) => {
  const company = await findOr404(Company, req.params.id);
  res.json(await company.update(validate(req.body, schema, { partial: true })));
});

router.post('/:id/reset-password', async (req, res) => {
  const company = await findOr404(Company, req.params.id);
  const { password } = validate(req.body, { password: passwordRule });
  await company.setPassword(password);
  await company.save();
  res.json({ message: 'Нууц үг шинэчлэгдлээ.' });
});

router.delete('/:id', async (req, res) => {
  const company = await findOr404(Company, req.params.id);
  const [regs, dues] = await Promise.all([
    Registration.count({ where: { companyId: company.id } }),
    Due.count({ where: { companyId: company.id, status: { [Op.ne]: 'unset' } } }),
  ]);
  if (regs || dues) throw conflict('Бүртгэл эсвэл татварын түүхтэй компанийг устгах боломжгүй. Идэвхгүй болгоно уу.');
  await company.destroy();
  res.json({ message: 'Компани устгагдлаа.' });
});

router.get('/:id/dues/:year', async (req, res) => {
  const year = parseYear(req.params.year);
  const { id } = await findOr404(Company, req.params.id);
  res.json(await Due.findOne({ where: { companyId: id, year } }) || emptyDue(id, year));
});

router.put('/:id/dues/:year', async (req, res) => {
  const year = parseYear(req.params.year);
  const { id } = await findOr404(Company, req.params.id);
  const data = validate(req.body, dueSchema, { partial: true });
  res.json(await changeDue(id, year, (due) => due.set(data)));
});

module.exports = router;
