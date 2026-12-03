const router = require('express').Router();
const { SportInfo, SportMatch } = require('../../models');
const { EVENT_STATUSES, MATCH_STAGES } = require('../../config/constants');
const { seasonYear } = require('../../config/env');
const { checkKind, getInfo, getMatches } = require('../../services/sports');
const { notFound } = require('../../services/errors');
const { validate, parseId, queryYear } = require('../../services/validate');

const infoSchema = {
  status: { label: 'Төлөв', enum: EVENT_STATUSES },
  date: { label: 'Огноо' },
  venue: { label: 'Байршил' },
};

const score = (label) => ({ label, type: 'number', min: 0, max: 100000 });
const matchSchema = {
  stage: { label: 'Шат', enum: MATCH_STAGES },
  zone: { label: 'Зон', max: 20 },
  teamA: { label: 'А баг', required: true },
  teamB: { label: 'Б баг', required: true },
  scoreA: score('А багийн оноо'),
  scoreB: score('Б багийн оноо'),
  when: { label: 'Хэзээ' },
};

router.param('kind', (req, res, next, kind) => {
  checkKind(kind);
  next();
});

const key = (req) => ({ sportKind: req.params.kind, year: queryYear(req, seasonYear) });

async function findMatch(req) {
  const match = await SportMatch.findOne({ where: { id: parseId(req.params.id), sportKind: req.params.kind } });
  if (!match) throw notFound('Тоглолт олдсонгүй.');
  return match;
}

router.get('/:kind/info', async (req, res) => {
  const { sportKind, year } = key(req);
  res.json(await getInfo(sportKind, year));
});

router.put('/:kind/info', async (req, res) => {
  const data = validate(req.body, infoSchema, { partial: true });
  const where = key(req);
  const current = await getInfo(where.sportKind, where.year);
  const defaults = { status: current.status, date: current.date, venue: current.venue };
  const [info] = await SportInfo.findOrCreate({ where, defaults });
  res.json(await info.update(data));
});

router.get('/:kind/matches', async (req, res) => {
  const { sportKind, year } = key(req);
  res.json({ items: await getMatches(sportKind, year) });
});

router.post('/:kind/matches', async (req, res) => {
  res.status(201).json(await SportMatch.create({ ...validate(req.body, matchSchema), ...key(req) }));
});

router.get('/:kind/matches/:id', async (req, res) => res.json(await findMatch(req)));

router.put('/:kind/matches/:id', async (req, res) => {
  const match = await findMatch(req);
  res.json(await match.update(validate(req.body, matchSchema, { partial: true })));
});

router.delete('/:kind/matches/:id', async (req, res) => {
  await (await findMatch(req)).destroy();
  res.json({ message: 'Тоглолт устгагдлаа.' });
});

module.exports = router;
