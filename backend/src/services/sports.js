const { SportInfo, SportMatch } = require('../models');
const C = require('../config/constants');
const { seasonYear } = require('../config/env');
const { notFound } = require('./errors');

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

async function getMatches(sportKind, year) {
  const rows = await SportMatch.findAll({ where: { sportKind, year }, order: [['zone', 'ASC'], ['id', 'ASC']] });
  return rows.sort((a, b) => STAGE_ORDER(a) - STAGE_ORDER(b));
}

module.exports = { checkKind, getInfo, getMatches };
