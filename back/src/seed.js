require('./config/env');
const { sequelize, Admin, Company, Due, Event, Notice, Registration, SportInfo, SportMatch } = require('./models');
const { MIN_PASSWORD } = require('./services/validate');
const data = require('./seedData');

const ALL = { Admin, Company, Due, Event, Notice, Registration, SportInfo, SportMatch };
const args = process.argv.slice(2);
const force = args.includes('--force');

// Зөвхөн байхгүй мөрийг нэмнэ. Админы хийсэн өөрчлөлтийг хэзээ ч дарж бичихгүй.
async function addAccount(Model, username, password, fields, transaction) {
  const existing = await Model.findOne({ where: { username }, transaction });
  if (existing) return [existing, false];
  const row = Model.build({ ...fields, username });
  await row.setPassword(password);
  return [await row.save({ transaction }), true];
}

// Хоосон биш хүснэгтүүдийн нэр
async function filledTables(transaction) {
  const filled = [];
  for (const [name, Model] of Object.entries(ALL)) {
    if (await Model.findOne({ attributes: ['id'], transaction })) filled.push(name);
  }
  return filled;
}

async function seed(transaction) {
  const unknown = args.filter((a) => a !== '--force');
  if (unknown.length) throw new Error(`Танихгүй тохиргоо: ${unknown.join(' ')}. Зөвхөн --force хэрэглэнэ.`);
  if (process.env.npm_config_force === 'true' && !force) {
    throw new Error('--force дамжаагүй. Ингэж бичнэ үү: npm run seed -- --force');
  }

  const filled = await filledTables(transaction);
  if (filled.length && !force) {
    console.log(`Өгөгдөл байгаа тул seed хийгээгүй (${filled.join(', ')}).`);
    console.log('Дутуу демо мөрийг нэмэх бол: npm run seed -- --force');
    return;
  }

  const password = process.env.SEED_ADMIN_PASSWORD || 'admin123';
  if (password.length < MIN_PASSWORD) throw new Error(`SEED_ADMIN_PASSWORD хамгийн багадаа ${MIN_PASSWORD} тэмдэгт байна.`);

  const added = {};
  const count = (name, created) => { added[name] = (added[name] || 0) + (created ? 1 : 0); };

  for (const [name, username, password] of data.companies) {
    const [company, created] = await addAccount(Company, username, password, { name }, transaction);
    count('companies', created);
    for (const due of data.dues[username] || []) {
      const [, made] = await Due.findOrCreate({ where: { companyId: company.id, year: due.year }, defaults: due, transaction });
      count('dues', made);
    }
  }
  for (const [i, event] of data.events.entries()) {
    const [, made] = await Event.findOrCreate({ where: { code: event.code }, defaults: { ...event, sortOrder: i + 1 }, transaction });
    count('events', made);
  }
  // Урвуу дарааллаар: апп дээр эхний мэдээ (no1) хамгийн дээр (id DESC) гарна
  for (const notice of [...data.notices].reverse()) {
    const [, made] = await Notice.findOrCreate({ where: { code: notice.code }, defaults: notice, transaction });
    count('notices', made);
  }
  for (const { sportKind, year, ...info } of data.sportInfo) {
    const [, made] = await SportInfo.findOrCreate({ where: { sportKind, year }, defaults: info, transaction });
    count('sportInfo', made);
  }
  for (const match of data.matches) {
    const { scoreA, scoreB, when, ...where } = match;
    const [, made] = await SportMatch.findOrCreate({ where, defaults: match, transaction });
    count('matches', made);
  }

  const [, created] = await addAccount(Admin, 'admin', password, { name: 'Супер админ', role: 'superadmin' }, transaction);
  console.log('Нэмэгдсэн мөр:', { ...added, matches: added.matches || 0 });
  console.log(created
    ? `Супер админ үүслээ: admin / ${password}  (нэвтэрмэгцээ солино уу)`
    : 'Супер админ аль хэдийн байна.');
}

// Нэг transaction: дундаа алдаа гарвал юу ч нэмэгдэхгүй
sequelize.transaction(seed)
  .catch((err) => {
    const noSchema = ['42P01', '42703'].includes(err.original?.code);
    console.error('Seed алдаа:', noSchema ? 'хүснэгтийн бүтэц бэлэн биш байна. Эхлээд npm run migrate ажиллуулна уу.' : err);
    process.exitCode = 1;
  })
  .finally(() => sequelize.close());
