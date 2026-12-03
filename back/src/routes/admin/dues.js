const router = require('express').Router();
const { Company, Due } = require('../../models');
const { DUE_STATUSES } = require('../../config/constants');
const { emptyDue, reviewReceipt } = require('../../services/dues');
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
  const companies = await Company.findAll({
    where: search,
    include: [{ model: Due, as: 'dues', where: { year }, required: false }],
    order: [['id', 'ASC']],
  });
  const rows = companies
    .map((c) => ({
      ...(c.dues[0]?.toJSON() ?? emptyDue(c.id, year)),
      company: { id: c.id, name: c.name, username: c.username },
    }))
    .filter((d) => !status || d.status === status);
  const p = paging(req);
  res.json(pageResult(rows.slice(p.offset, p.offset + p.limit), rows.length, p));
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
