const { Registration, SportInfo, SportMatch } = require('../models');
const C = require('../config/constants');
const { seasonYear } = require('../config/env');
const { bad, notFound } = require('./errors');

function checkKind(kind) {
  if (!C.SPORT_KINDS.includes(kind)) throw notFound('Спортын төрөл олдсонгүй.');
  return kind;
}

async function getInfo(sportKind, year) {
  const row = await SportInfo.findOne({ where: { sportKind, year } });
  return row || {
    id: null,
    sportKind,
    year,
    // Аппын анхны төлөв зөвхөн одоогийн улиралд хамаарна
    status: year === seasonYear ? C.SPORT_DEFAULT_STATUS[sportKind] : 'completed',
    date: 'Огноо зарлагдана',
    venue: 'Байршил зарлагдана',
  };
}

const STAGE_ORDER = (m) => C.MATCH_STAGES.indexOf(m.stage);

// Багийн нэрийг бүртгэлээс шинээр уншина: бүртгэлийн нэр өөрчлөгдсөн ч тоглолт дээр зөв харагдана
const teamInclude = ['teamAReg', 'teamBReg'].map((as) => ({ model: Registration, as, attributes: ['id', 'teamName'] }));

function matchJson(match) {
  const { teamAReg, teamBReg, ...data } = match.toJSON();
  if (teamAReg) data.teamA = teamAReg.teamName;
  if (teamBReg) data.teamB = teamBReg.teamName;
  return data;
}

async function getMatches(sportKind, year) {
  const rows = await SportMatch.findAll({
    where: { sportKind, year }, include: teamInclude, order: [['zone', 'ASC'], ['id', 'ASC']],
  });
  return rows.sort((a, b) => STAGE_ORDER(a) - STAGE_ORDER(b)).map(matchJson);
}

// HTML matchForm-ийн шалгалт: тухайн спортын (тухайн оны) батлагдсан, хоёр өөр баг.
// Буцаах утга: хадгалах багийн нэрс.
async function checkMatchTeams(sportKind, year, teamARegId, teamBRegId) {
  if (teamARegId === teamBRegId) throw bad('Батлагдсан хоёр өөр баг сонгоно уу.');
  const regs = await Registration.findAll({ where: { id: [teamARegId, teamBRegId] } });
  const find = (id) => regs.find((r) => r.id === id);
  const ok = (r) => r && r.status === 'approved' && r.sportKind === sportKind && r.sportYear === year;
  if (!ok(find(teamARegId)) || !ok(find(teamBRegId))) {
    throw bad(`Хоёр баг хоёулаа ${C.SPORT_NAMES[sportKind]} (${year})-ийн батлагдсан бүртгэл байх ёстой.`);
  }
  return { teamA: find(teamARegId).teamName, teamB: find(teamBRegId).teamName };
}

module.exports = { checkKind, getInfo, getMatches, matchJson, teamInclude, checkMatchTeams };
