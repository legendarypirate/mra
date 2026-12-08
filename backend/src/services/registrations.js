const { Op } = require('sequelize');
const { sequelize, Company, Due, Event, Registration, SportInfo } = require('../models');
const { seasonYear } = require('../config/env');
const C = require('../config/constants');
const { ApiError, bad, conflict, notFound } = require('./errors');

const fields = {
  teamName: { label: 'Багийн нэр' },
  gender: { label: 'Ангилал' },
  captain: { label: 'Ахлагч / хариуцсан ажилтан' },
  phone: { label: 'Утас', max: 50 },
  note: { label: 'Нэмэлт тайлбар', long: true },
  players: { label: 'Тоглогчид', type: 'players', required: true },
};

const createFields = {
  eventId: { label: 'Арга хэмжээ', type: 'int', required: true },
  sportKind: { label: 'Спортын төрөл', enum: C.SPORT_KINDS },
  ...fields,
};

// Аппын 'ev-sports' нь kind === 'sports' цорын ганц арга хэмжээ
const isSports = (event) => event?.kind === 'sports';
const gendersFor = (event) => (event.category === 'sport' ? C.SPORT_GENDERS : C.OTHER_GENDERS);

function checkGender(event, gender) {
  const options = gendersFor(event);
  if (!gender) return options[0];
  if (!options.includes(gender)) throw bad(`Ангилал дараахын нэг байна: ${options.join(', ')}.`);
  return gender;
}

async function sportStatus(sportKind, transaction) {
  const info = await SportInfo.findOne({ where: { sportKind, year: seasonYear }, transaction });
  return info?.status ?? C.SPORT_DEFAULT_STATUS[sportKind];
}

// app/lib/app_state.dart registerBlockReason()-ийн хуулбар. Алдаа бол throw хийнэ.
// ('guest' шалтгааныг requireCompany middleware шалгадаг.)
async function assertCanRegister(event, companyId, sportKind, transaction) {
  if (isSports(event)
    && (!C.TEAM_SPORT_KINDS.includes(sportKind) || await sportStatus(sportKind, transaction) !== 'open')) {
    throw conflict('Энэ спортын бүртгэл нээлттэй биш байна.');
  }
  if (!event || !C.REGISTRABLE_STATUSES.includes(event.status)) {
    throw conflict('Энэ арга хэмжээний бүртгэл нээлттэй биш байна.');
  }
  if (event.requiresDues) {
    const due = await Due.findOne({ where: { companyId, year: seasonYear }, transaction });
    if (due?.status !== 'paid') {
      throw new ApiError(403, `Энэ арга хэмжээнд ${seasonYear} оны татвар баталгаажсан байх ёстой.`);
    }
  }
}

// Татгалзсан бүртгэл давхардалд орохгүй.
// Спорт: нэг компани хэд хэдэн баг оруулж болно; ижил нэр + ангилалтай багийг л хориглоно.
// Бусад: нэг арга хэмжээнд нэг компани нэг удаа.
async function assertNoDuplicate(reg, event, transaction) {
  const where = {
    companyId: reg.companyId,
    eventId: reg.eventId,
    status: { [Op.ne]: 'rejected' },
    ...(reg.id && { id: { [Op.ne]: reg.id } }),
  };
  if (event.category === 'sport') {
    Object.assign(where, { sportKind: reg.sportKind ?? null, sportYear: reg.sportYear ?? null, gender: reg.gender });
  }
  const others = await Registration.findAll({ where, transaction });
  const name = (v) => v.trim().toLowerCase();
  const dup = event.category === 'sport'
    ? others.some((o) => name(o.teamName) === name(reg.teamName || ''))
    : others.length > 0;
  if (dup) {
    throw conflict(event.category === 'sport'
      ? 'Энэ нэр, ангилалтай баг аль хэдийн бүртгэгдсэн байна.'
      : 'Танай байгууллага энэ арга хэмжээнд аль хэдийн бүртгүүлсэн байна.');
  }
}

// Компанийн мөрийг түгжсэнээр зэрэг ирсэн 2 хүсэлт давхар бүртгэл үүсгэхгүй
const withCompanyLock = (companyId, work) => sequelize.transaction(async (transaction) => {
  const company = await Company.findByPk(companyId, { lock: transaction.LOCK.UPDATE, transaction });
  if (!company) throw notFound('Компани олдсонгүй.');
  return work(transaction);
});

// skipRules: админ хаалттай арга хэмжээнд гараар бүртгэх үед. Давхардлыг үргэлж шалгана.
const createRegistration = (companyId, data, { skipRules = false } = {}) => withCompanyLock(companyId, async (transaction) => {
  const event = await Event.findByPk(data.eventId, { transaction });
  if (!event) throw notFound('Арга хэмжээ олдсонгүй.');
  if (!skipRules) await assertCanRegister(event, companyId, data.sportKind, transaction);
  if (isSports(event) && !data.sportKind) throw bad('Спортын төрлөө сонгоно уу.');
  const reg = {
    ...data,
    companyId,
    status: 'pending',
    gender: checkGender(event, data.gender),
    sportKind: isSports(event) ? data.sportKind : null,
    sportYear: isSports(event) ? seasonYear : null,
  };
  await assertNoDuplicate(reg, event, transaction);
  return Registration.create(reg, { transaction });
});

// Засах, батлах, татгалзах: түгжээд, өөрчлөөд, давхардлыг дахин шалгана
// companyId өгвөл зөвхөн тухайн компанийн бүртгэлийг олно (HR).
async function changeRegistration(id, apply, { companyId } = {}) {
  const found = await Registration.findOne({ where: { id, ...(companyId && { companyId }) } });
  if (!found) throw notFound('Бүртгэл олдсонгүй.');
  return withCompanyLock(found.companyId, async (transaction) => {
    const reg = await Registration.findByPk(id, { transaction });
    if (!reg) throw notFound('Бүртгэл олдсонгүй.');
    const event = await Event.findByPk(reg.eventId, { transaction });
    apply(reg, event);
    if (reg.status !== 'rejected') await assertNoDuplicate(reg, event, transaction);
    return reg.save({ transaction });
  });
}

module.exports = { fields, createFields, checkGender, createRegistration, changeRegistration, withCompanyLock };
