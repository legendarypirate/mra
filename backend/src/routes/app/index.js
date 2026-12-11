const router = require('express').Router();
const { Company, Due, Event, Notice, Registration } = require('../../models');
const { EVENT_CATEGORIES } = require('../../config/constants');
const { seasonYear } = require('../../config/env');
const { requireCompany, optionalCompany } = require('../../middleware/auth');
const loginLimit = require('../../middleware/loginLimit');
const { login } = require('../../services/auth');
const { emptyDue, submitReceipt } = require('../../services/dues');
const { conflict, notFound } = require('../../services/errors');
const regs = require('../../services/registrations');
const { checkKind, getInfo, getMatches } = require('../../services/sports');
const { validate, parseId, parseYear, queryEnum, queryYear, searchWhere } = require('../../services/validate');

// adminNote-г зориуд харуулна: HR татгалзсан шалтгаанаа мэдэх ёстой
const ownRegs = (companyId) => Registration.findAll({
  where: { companyId },
  include: [{ model: Event, as: 'event', attributes: ['id', 'code', 'title', 'category', 'kind', 'status'] }],
  order: [['id', 'DESC']],
});

router.post('/auth/login', loginLimit(), async (req, res) => {
  const { token, user } = await login(Company, 'company', req.body, 'HR нэвтрэх нэр эсвэл код буруу байна.');
  res.json({ token, company: user });
});

// ---- Нээлттэй ----
router.get('/events', async (req, res) => {
  const category = queryEnum(req, 'category', EVENT_CATEGORIES);
  const items = await Event.findAll({
    where: { ...searchWhere(req, ['title', 'subtitle', 'date']), ...(category && { category }) },
    order: [['sortOrder', 'ASC'], ['id', 'ASC']],
  });
  res.json({ items });
});

// id нь тоо эсвэл аппын хуучин код ('ev-sports') байж болно
router.get('/events/:id', async (req, res) => {
  const { id } = req.params;
  const where = /^\d+$/.test(id) ? { id: parseId(id) } : { code: id.replaceAll('\0', '') };
  const event = await Event.findOne({ where });
  if (!event) throw notFound('Арга хэмжээ олдсонгүй.');
  res.json(event);
});

router.get('/notices', optionalCompany, async (req, res) => {
  const items = await Notice.findAll({
    where: { published: true, ...(!req.company && { audience: 'public' }) },
    order: [['id', 'DESC']],
  });
  res.json({ items });
});

router.get('/sports/:kind', async (req, res) => {
  const kind = checkKind(req.params.kind);
  const year = queryYear(req, seasonYear);
  const [info, matches] = await Promise.all([getInfo(kind, year), getMatches(kind, year)]);
  res.json({ kind, year, seasonYear, info, matches });
});

// Гишүүдийн жагсаалт: зөвхөн идэвхтэй компанийн нэр (нэвтрэх нэр, холбоо барих мэдээлэл гарахгүй)
router.get('/companies', async (req, res) => {
  const items = await Company.findAll({
    where: { active: true, ...searchWhere(req, ['name']) },
    attributes: ['id', 'name'],
    order: [['name', 'ASC']],
  });
  res.json({ items: items.map(({ id, name }) => ({ id, name })) });
});

// ---- Зөвхөн HR ----
router.get('/me', requireCompany, async (req, res) => {
  const rows = await Due.findAll({ where: { companyId: req.company.id }, order: [['year', 'DESC']] });
  // Аппын харуулдаг өмнөх, одоогийн, дараагийн он: мөргүй бол 'unset' (жилийн татвар)
  const dues = rows.map((d) => d.toJSON());
  for (const year of [seasonYear - 1, seasonYear, seasonYear + 1]) {
    if (!dues.some((d) => d.year === year)) dues.push(emptyDue(req.company.id, year));
  }
  dues.sort((a, b) => b.year - a.year);
  res.json({ company: req.company, seasonYear, dues });
});

router.get('/registrations', requireCompany, async (req, res) => {
  res.json({ items: await ownRegs(req.company.id) });
});

router.post('/registrations', requireCompany, async (req, res) => {
  const data = validate(req.body, regs.createFields);
  res.status(201).json(await regs.createRegistration(req.company.id, data));
});

// Арга хэмжээ, спортын төрлийг сольж болохгүй. Апптай адил: хаагдсан арга хэмжээний хүлээгдэж буй бүртгэлийг засаж болно.
router.put('/registrations/:id', requireCompany, async (req, res) => {
  const id = parseId(req.params.id);
  const data = validate(req.body, regs.fields, { partial: true });
  res.json(await regs.changeRegistration(id, (reg, event) => {
    if (reg.status !== 'pending') throw conflict('Зөвхөн хүлээгдэж буй бүртгэлийг засах боломжтой.');
    if ('gender' in data) data.gender = regs.checkGender(event, data.gender);
    reg.set(data);
  }, { companyId: req.company.id }));
});

router.delete('/registrations/:id', requireCompany, async (req, res) => {
  const id = parseId(req.params.id);
  // Түгжээ: админ яг энэ мөчид батлавал устгахгүй
  await regs.withCompanyLock(req.company.id, async (transaction) => {
    const reg = await Registration.findOne({ where: { id, companyId: req.company.id }, transaction });
    if (!reg) throw notFound('Бүртгэл олдсонгүй.');
    if (reg.status !== 'pending') throw conflict('Зөвхөн хүлээгдэж буй бүртгэлийг цуцлах боломжтой.');
    await reg.destroy({ transaction });
  });
  res.json({ message: 'Бүртгэл цуцлагдлаа.' });
});

router.post('/dues/:year/receipt', requireCompany, async (req, res) => {
  const year = parseYear(req.params.year);
  const data = validate(req.body, {
    reference: { label: 'Гүйлгээний утга / баримтын дугаар', required: true },
    paidDate: { label: 'Төлсөн огноо', type: 'date', required: true },
  });
  res.json(await submitReceipt(req.company.id, year, data));
});

module.exports = router;
