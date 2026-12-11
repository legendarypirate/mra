const router = require('express').Router();
const { Company, Due } = require('../../models');
const { DUE_STATUSES, DUE_STATUS_LABELS } = require('../../config/constants');
const { seasonYear } = require('../../config/env');
const { reviewReceipt, duesForYear } = require('../../services/dues');
const { toCsv } = require('../../services/csv');
const { amountRule, validate, queryEnum, queryYear, searchWhere, paging, pageResult, paginate, findOr404 } = require('../../services/validate');

const company = (where) => ({ model: Company, as: 'company', attributes: ['id', 'name', 'username'], where });

router.get('/', async (req, res) => {
  const year = queryYear(req);
  const status = queryEnum(req, 'status', DUE_STATUSES);
  const search = searchWhere(req, ['name', 'username']);

  if (!year) {
    return res.json(await paginate(Due, req, {
      where: status ? { status } : {},
      include: [company(search)],
      order: [['year', 'DESC'], ['id', 'ASC']],
    }));
  }

  // Он сонгосон бол дүн оруулаагүй компанийг ч 'unset' гэж харуулна
  const rows = await duesForYear(year, { where: search, status });
  const p = paging(req);
  res.json(pageResult(rows.slice(p.offset, p.offset + p.limit), rows.length, p));
});

// HTML export-fees: ?year= (үндсэн нь SEASON_YEAR), ?status=, ?q=
router.get('/export', async (req, res) => {
  const year = queryYear(req, seasonYear);
  const rows = await duesForYear(year, {
    where: searchWhere(req, ['name', 'username']),
    status: queryEnum(req, 'status', DUE_STATUSES),
  });
  const header = ['Компани', 'HR нэвтрэх нэр', 'Он', 'Татварын дүн', 'Төлөв', 'Төлсөн огноо', 'Төлөх огноо', 'Тайлбар'];
  const csv = toCsv([header, ...rows.map((d) => [
    d.company.name, d.company.username, year, d.amount, DUE_STATUS_LABELS[d.status], d.paidDate, d.dueDate, d.reference,
  ])]);
  res.set('Content-Type', 'text/csv; charset=utf-8');
  res.set('Content-Disposition', `attachment; filename="dues-${year}.csv"`);
  res.send(csv);
});

router.post('/:id/approve', async (req, res) => {
  const due = await findOr404(Due, req.params.id);
  const { amount } = validate(req.body ?? {}, { amount: amountRule });
  res.json(await reviewReceipt(due, true, amount));
});

router.post('/:id/reject', async (req, res) => {
  res.json(await reviewReceipt(await findOr404(Due, req.params.id), false));
});

module.exports = router;
