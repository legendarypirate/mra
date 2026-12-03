require('./config/env');
const { sequelize, Admin, Company, Due, Event, Notice, SportInfo, SportMatch } = require('./models');
const data = require('./seedData');

// Зөвхөн байхгүй мөрийг нэмнэ. Админы хийсэн өөрчлөлтийг хэзээ ч дарж бичихгүй.
async function addAccount(Model, username, password, fields) {
  const existing = await Model.findOne({ where: { username } });
  if (existing) return [existing, false];
  const row = Model.build({ ...fields, username });
  await row.setPassword(password);
  return [await row.save(), true];
}

async function seed() {
  await sequelize.sync({ alter: true });
  const added = {};
  const count = (name, created) => { added[name] = (added[name] || 0) + (created ? 1 : 0); };

  for (const [name, username, password] of data.companies) {
    const [company, created] = await addAccount(Company, username, password, { name });
    count('companies', created);
    for (const due of data.dues[username] || []) {
      const [, made] = await Due.findOrCreate({ where: { companyId: company.id, year: due.year }, defaults: due });
      count('dues', made);
    }
  }
  for (const [i, event] of data.events.entries()) {
    const [, made] = await Event.findOrCreate({ where: { code: event.code }, defaults: { ...event, sortOrder: i + 1 } });
    count('events', made);
  }
  // Урвуу дарааллаар: апп дээр эхний мэдээ (no1) хамгийн дээр (id DESC) гарна
  for (const notice of [...data.notices].reverse()) {
    const [, made] = await Notice.findOrCreate({ where: { code: notice.code }, defaults: notice });
    count('notices', made);
  }
  for (const { sportKind, year, ...info } of data.sportInfo) {
    const [, made] = await SportInfo.findOrCreate({ where: { sportKind, year }, defaults: info });
    count('sportInfo', made);
  }
  for (const match of data.matches) {
    const { scoreA, scoreB, when, ...where } = match;
    const [, made] = await SportMatch.findOrCreate({ where, defaults: match });
    count('matches', made);
  }

  const password = process.env.SEED_ADMIN_PASSWORD || 'admin123';
  const [, created] = await addAccount(Admin, 'admin', password, { name: 'Супер админ', role: 'superadmin' });
  console.log('Нэмэгдсэн мөр:', { ...added, matches: added.matches || 0 });
  console.log(created
    ? `Супер админ үүслээ: admin / ${password}  (нэвтэрмэгцээ солино уу)`
    : 'Супер админ аль хэдийн байна.');
}

seed()
  .catch((err) => {
    console.error('Seed алдаа:', err);
    process.exitCode = 1;
  })
  .finally(() => sequelize.close());
