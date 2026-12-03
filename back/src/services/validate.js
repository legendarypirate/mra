const { Op } = require('sequelize');
const { bad, notFound } = require('./errors');

const MAX_INT = 2147483647;

// YYYY-MM-DD, бодит өдөр эсэхийг шалгана
function isDate(value) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) return false;
  const d = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(d.getTime()) && d.toISOString().startsWith(value);
}

const isInt = (value) => (typeof value === 'number' || /^-?\d{1,10}$/.test(String(value)))
  && Number.isInteger(Number(value)) && Math.abs(Number(value)) <= MAX_INT;

function checkValue(value, rule) {
  const { label, type = 'string' } = rule;

  if (type === 'bool') {
    if (value === true || value === 'true') return true;
    if (value === false || value === 'false') return false;
    throw bad(`«${label}» талбар true эсвэл false байх ёстой.`);
  }

  if (type === 'int' || type === 'number') {
    const ok = type === 'int'
      ? isInt(value)
      : (typeof value === 'number' || (typeof value === 'string' && value.trim() !== '')) && Number.isFinite(Number(value));
    if (!ok) throw bad(`«${label}» талбар тоо байх ёстой.`);
    const n = Number(value);
    if (rule.min !== undefined && n < rule.min) throw bad(`«${label}» хамгийн багадаа ${rule.min} байна.`);
    if (rule.max !== undefined && n > rule.max) throw bad(`«${label}» хамгийн ихдээ ${rule.max} байна.`);
    return n;
  }

  if (type === 'players') {
    if (!Array.isArray(value)) throw bad('Тоглогчдын жагсаалт буруу байна.');
    if (value.length > 100) throw bad('Тоглогчдын тоо 100-аас хэтрэхгүй.');
    const players = value.map((p) => {
      if (!p || typeof p !== 'object') throw bad('Тоглогчийн мэдээлэл буруу байна.');
      return {
        name: checkValue(p.name ?? '', { label: 'Тоглогчийн нэр', max: 150 }),
        sub: checkValue(p.sub ?? '', { label: 'Дугаар / үүрэг', max: 150 }),
      };
    }).filter((p) => p.name);
    if (!players.length) throw bad('Дор хаяж нэг хүний нэр оруулна уу.');
    return players;
  }

  if (typeof value !== 'string' || value.includes('\0')) throw bad(`«${label}» талбар текст байх ёстой.`);
  const text = rule.raw ? value : value.trim();
  if (rule.required && !text) throw bad(`«${label}» талбарыг бөглөнө үү.`);
  if (rule.min && text.length < rule.min) throw bad(`«${label}» хамгийн багадаа ${rule.min} тэмдэгт байна.`);
  const max = rule.max ?? (rule.long ? 20000 : 255);
  if (text.length > max) throw bad(`«${label}» хамгийн ихдээ ${max} тэмдэгт байна.`);
  if (rule.enum && !rule.enum.includes(text)) throw bad(`«${label}» буруу утгатай байна.`);
  if (text && type === 'date' && !isDate(text)) throw bad(`«${label}» YYYY-MM-DD хэлбэртэй байх ёстой.`);
  if (text && type === 'email' && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(text)) throw bad('И-мэйл хаяг буруу байна.');
  if (text && type === 'https' && !/^https:\/\/\S+$/i.test(text)) throw bad(`«${label}» https:// холбоос байх ёстой.`);
  if (text && type === 'username' && !/^[a-zA-Z0-9._-]{3,50}$/.test(text)) {
    throw bad('Нэвтрэх нэр 3–50 тэмдэгт, зөвхөн латин үсэг, тоо, цэг, зураас байна.');
  }
  // bcrypt 72 байтаас цааш тоохгүй
  if (type === 'password' && Buffer.byteLength(text) > 72) throw bad('Нууц үг хэт урт байна.');
  return text;
}

// Зөвхөн schema-д байгаа талбарыг буцаана. partial = PUT үед ирээгүй талбарыг алгасна.
function validate(body, schema, { partial = false } = {}) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw bad('Илгээсэн мэдээлэл буруу байна.');
  const out = {};
  for (const [key, rule] of Object.entries(schema)) {
    const value = body[key];
    if (value === undefined || (value === null && !partial)) {
      if (rule.required && !partial) throw bad(`«${rule.label}» талбарыг бөглөнө үү.`);
      continue;
    }
    if (value === null) throw bad(`«${rule.label}» талбар хоосон байж болохгүй.`);
    out[key] = checkValue(value, rule);
  }
  return out;
}

const MIN_PASSWORD = 8;
const passwordRule = { label: 'Нууц үг', type: 'password', raw: true, required: true, min: MIN_PASSWORD, max: 72 };

const amountRule = { label: 'Дүн', type: 'number', min: 0, max: 999999999999 };

function parseId(value) {
  if (!/^\d{1,10}$/.test(String(value)) || Number(value) > MAX_INT) throw notFound();
  return Number(value);
}

function parseYear(value) {
  if (!/^\d{4}$/.test(String(value)) || Number(value) < 2000 || Number(value) > 2100) {
    throw bad('Он буруу байна.');
  }
  return Number(value);
}

// ?key= шүүлтүүрийг унших. Байхгүй бол undefined.
function queryText(req, key) {
  const value = req.query[key];
  if (value === undefined || value === '') return undefined;
  if (typeof value !== 'string' || value.includes('\0')) throw bad('Хайлтын утга буруу байна.');
  return value.trim() || undefined;
}

function queryEnum(req, key, values) {
  const value = queryText(req, key);
  if (value !== undefined && !values.includes(value)) throw bad(`«${key}» шүүлтүүр буруу байна.`);
  return value;
}

function queryYear(req, fallback) {
  const value = queryText(req, 'year');
  return value === undefined ? fallback : parseYear(value);
}

function queryId(req, key) {
  const value = queryText(req, key);
  if (value === undefined) return undefined;
  if (!/^\d{1,10}$/.test(value) || Number(value) > MAX_INT) throw bad(`«${key}» шүүлтүүр буруу байна.`);
  return Number(value);
}

// ?q= хайлт: өгсөн баганууд дээр ILIKE
function searchWhere(req, columns) {
  const q = queryText(req, 'q');
  if (!q) return {};
  const pattern = `%${q.replace(/[\\%_]/g, '\\$&')}%`;
  return { [Op.or]: columns.map((c) => ({ [c]: { [Op.iLike]: pattern } })) };
}

function paging(req) {
  const num = (key, def, max) => {
    const n = Number(queryText(req, key) ?? def);
    if (!Number.isInteger(n) || n < 1) throw bad('Хуудаслалт буруу байна.');
    return Math.min(n, max);
  };
  const page = num('page', 1, 100000);
  const limit = num('limit', 20, 100);
  return { page, limit, offset: (page - 1) * limit };
}

const pageResult = (items, total, { page, limit }) => ({
  items, total, page, limit, pages: Math.ceil(total / limit),
});

async function paginate(Model, req, options) {
  const p = paging(req);
  const { rows, count } = await Model.findAndCountAll({
    distinct: true, ...options, limit: p.limit, offset: p.offset,
  });
  return pageResult(rows, count, p);
}

async function findOr404(Model, id, options) {
  const row = await Model.findByPk(parseId(id), options);
  if (!row) throw notFound();
  return row;
}

module.exports = {
  validate, MIN_PASSWORD, passwordRule, amountRule, parseId, parseYear, queryText, queryEnum, queryYear, queryId,
  searchWhere, paging, pageResult, paginate, findOr404,
};
