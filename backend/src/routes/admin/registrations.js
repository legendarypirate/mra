const router = require('express').Router();
const { Op } = require('sequelize');
const { Company, Event, Registration, SportMatch } = require('../../models');
const { REG_STATUSES, REG_STATUS_LABELS, SPORT_KINDS, SPORT_NAMES } = require('../../config/constants');
const regs = require('../../services/registrations');
const { conflict } = require('../../services/errors');
const { toCsv } = require('../../services/csv');
const {
  validate, parseId, queryEnum, queryId, searchWhere, paginate, findOr404,
} = require('../../services/validate');

const include = [
  { model: Company, as: 'company', attributes: ['id', 'name', 'username', 'contact', 'email'] },
  { model: Event, as: 'event', attributes: ['id', 'code', 'title', 'category', 'kind', 'status'] },
];
const noteRule = (required) => ({ adminNote: { label: 'Админы тайлбар', long: true, required } });

function listOptions(req) {
  const eventId = queryId(req, 'eventId');
  const companyId = queryId(req, 'companyId');
  const status = queryEnum(req, 'status', REG_STATUSES);
  const sportKind = queryEnum(req, 'sportKind', SPORT_KINDS);
  return {
    where: {
      ...searchWhere(req, ['teamName', 'captain', 'phone', '$company.name$']),
      ...(eventId && { eventId }),
      ...(companyId && { companyId }),
      ...(status && { status }),
      ...(sportKind && { sportKind }),
    },
    include,
    order: [['createdAt', 'DESC'], ['id', 'DESC']],
  };
}

router.get('/', async (req, res) => res.json(await paginate(Registration, req, listOptions(req))));

router.get('/export', async (req, res) => {
  const rows = await Registration.findAll(listOptions(req));
  const header = ['ID', 'Огноо', 'Арга хэмжээ', 'Компани', 'Спорт', 'Он', 'Багийн нэр', 'Ангилал', 'Ахлагч', 'Утас', 'Тоглогчид', 'Тайлбар', 'Төлөв', 'Админы тайлбар'];
  const csv = toCsv([header, ...rows.map((r) => [
    r.id, r.createdAt.toISOString().slice(0, 10), r.event.title, r.company.name, SPORT_NAMES[r.sportKind] || '', r.sportYear || '',
    r.teamName, r.gender, r.captain, r.phone,
    r.players.map((p) => (p.sub ? `${p.name} (${p.sub})` : p.name)).join('; '),
    r.note, REG_STATUS_LABELS[r.status], r.adminNote,
  ])]);
  res.set('Content-Type', 'text/csv; charset=utf-8');
  res.set('Content-Disposition', 'attachment; filename="registrations.csv"');
  res.send(csv);
});

router.get('/:id', async (req, res) => res.json(await findOr404(Registration, req.params.id, { include })));

router.post('/', async (req, res) => {
  const { companyId, ...data } = validate(req.body, {
    ...regs.createFields,
    ...noteRule(false),
    companyId: { label: 'Компани', type: 'int', required: true },
  });
  res.status(201).json(await regs.createRegistration(companyId, data, { skipRules: true }));
});

router.put('/:id', async (req, res) => {
  const data = validate(req.body, { ...regs.fields, ...noteRule(false) }, { partial: true });
  res.json(await regs.changeRegistration(parseId(req.params.id), (reg, event) => {
    if ('gender' in data) data.gender = regs.checkGender(event, data.gender);
    reg.set(data);
  }));
});

function review(status, noteRequired, already) {
  return async (req, res) => {
    const data = validate(req.body ?? {}, noteRule(noteRequired));
    res.json(await regs.changeRegistration(parseId(req.params.id), (reg) => {
      if (reg.status === status) throw conflict(already);
      reg.set({ ...data, status });
    }));
  };
}
router.post('/:id/approve', review('approved', false, 'Энэ бүртгэл аль хэдийн батлагдсан байна.'));
router.post('/:id/reject', review('rejected', true, 'Энэ бүртгэлээс аль хэдийн татгалзсан байна.'));

router.delete('/:id', async (req, res) => {
  const reg = await findOr404(Registration, req.params.id);
  const inMatches = await SportMatch.count({ where: { [Op.or]: [{ teamARegId: reg.id }, { teamBRegId: reg.id }] } });
  if (inMatches) throw conflict('Энэ баг тоглолтод орсон тул бүртгэлийг устгах боломжгүй. Эхлээд тоглолтыг устгана уу.');
  await reg.destroy();
  res.json({ message: 'Бүртгэл устгагдлаа.' });
});

module.exports = router;
