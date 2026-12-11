const router = require('express').Router();
const { SportInfo, SportMatch } = require('../../models');
const { EVENT_STATUSES, MATCH_STAGES } = require('../../config/constants');
const { seasonYear } = require('../../config/env');
const {
  checkKind, getInfo, getMatches, matchJson, teamInclude, checkMatchTeams,
} = require('../../services/sports');
const { bad, notFound } = require('../../services/errors');
const { validate, parseId, queryYear } = require('../../services/validate');

const infoSchema = {
  status: { label: 'Төлөв', enum: EVENT_STATUSES },
  date: { label: 'Огноо' },
  venue: { label: 'Байршил' },
};

const score = (label) => ({ label, type: 'number', min: 0, max: 100000 });
// Багийг нэрээр биш, батлагдсан бүртгэлийн id-аар сонгоно (HTML matchForm)
const matchSchema = {
  stage: { label: 'Шат', enum: MATCH_STAGES },
  zone: { label: 'Зон', max: 20 },
  teamARegId: { label: 'А баг', type: 'int', required: true },
  teamBRegId: { label: 'Б баг', type: 'int', required: true },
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
  const match = await SportMatch.findOne({ where: { id: parseId(req.params.id), sportKind: req.params.kind }, include: teamInclude });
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
  const data = validate(req.body, matchSchema);
  const where = key(req);
  const names = await checkMatchTeams(where.sportKind, where.year, data.teamARegId, data.teamBRegId);
  const match = await SportMatch.create({ ...data, ...names, ...where });
  res.status(201).json(matchJson(await match.reload({ include: teamInclude })));
});

router.get('/:kind/matches/:id', async (req, res) => res.json(matchJson(await findMatch(req))));

router.put('/:kind/matches/:id', async (req, res) => {
  const match = await findMatch(req);
  const data = validate(req.body, matchSchema, { partial: true });
  // Аль нэг багийг сольсон ч, өмнө нь нэрээр оруулсан тоглолтыг засаж байгаа ч хоёр багийг дахин шалгана
  const teamARegId = data.teamARegId ?? match.teamARegId;
  const teamBRegId = data.teamBRegId ?? match.teamBRegId;
  if (!teamARegId || !teamBRegId) throw bad('Хоёр багийн бүртгэлийг сонгоно уу.');
  const names = await checkMatchTeams(match.sportKind, match.year, teamARegId, teamBRegId);
  await match.update({ ...data, teamARegId, teamBRegId, ...names });
  res.json(matchJson(await match.reload({ include: teamInclude })));
});

router.delete('/:kind/matches/:id', async (req, res) => {
  await (await findMatch(req)).destroy();
  res.json({ message: 'Тоглолт устгагдлаа.' });
});

module.exports = router;
