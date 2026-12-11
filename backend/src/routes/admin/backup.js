// MRA_Web_Admin_v12.html export-backup / import-backup-ийн сервер хувилбар.
// Зөвхөн супер админ (компанийн нууц үгийн hash агуулна). Админ эрхүүд нөөцөд орохгүй, сэргээхэд өөрчлөгдөхгүй.
const express = require('express');
const {
  sequelize, Company, Due, Event, Notice, Registration, SportInfo, SportMatch,
} = require('../../models');
const { bad } = require('../../services/errors');

const router = express.Router();

const FORMAT = 'mra-connect-backup';
const VERSION = 1;

// Оруулах дараалал (FK-ийн дагуу). Устгахдаа эсрэгээр нь.
const TABLES = [
  ['companies', Company],
  ['events', Event],
  ['notices', Notice],
  ['sportInfos', SportInfo],
  ['dues', Due],
  ['registrations', Registration],
  ['sportMatches', SportMatch],
];

const BCRYPT = /^\$2[aby]\$\d{2}\$[./A-Za-z0-9]{53}$/;

router.get('/', async (req, res) => {
  const data = {};
  for (const [name, Model] of TABLES) {
    // raw: toJSON() passwordHash-ийг нуудаг; нөөцөөс сэргээхэд хэрэгтэй
    data[name] = await Model.findAll({ raw: true, order: [['id', 'ASC']] });
  }
  for (const c of data.companies) delete c.tokenVersion;
  const stamp = new Date().toISOString();
  res.set('Content-Disposition', `attachment; filename="mra-backup-${stamp.slice(0, 10)}.json"`);
  res.json({ format: FORMAT, version: VERSION, exportedAt: stamp, data });
});

// Нөөц нь 1MB-аас том байж болно. index.js энэ замд ерөнхий JSON parser-ийг алгасдаг;
// энд нэвтрэлт шалгасны дараа л уншина.
router.post('/import', express.json({ limit: '50mb' }), async (req, res) => {
  const body = req.body;
  if (body?.format !== FORMAT || body.version !== VERSION || !body.data || typeof body.data !== 'object') {
    throw bad(`Нөөцийн файл буруу байна (format: "${FORMAT}", version: ${VERSION} байх ёстой).`);
  }
  for (const [name] of TABLES) {
    if (!Array.isArray(body.data[name])) throw bad(`Нөөцөд «${name}» жагсаалт алга.`);
  }

  // Бүх мөрийг DB-д хүрэхээс өмнө шалгана
  for (const [name, Model] of TABLES) {
    for (const [i, row] of body.data[name].entries()) {
      if (!row || typeof row !== 'object' || !Number.isInteger(row.id) || row.id < 1) {
        throw bad(`«${name}» ${i + 1}-р мөрийн id буруу байна.`);
      }
      if (Model === Company && !BCRYPT.test(row.passwordHash ?? '')) {
        throw bad(`«companies» ${i + 1}-р мөрийн passwordHash буруу байна.`);
      }
      try {
        await Model.build(row).validate();
      } catch {
        throw bad(`«${name}» ${i + 1}-р мөр (id ${row.id}) буруу байна.`);
      }
    }
  }

  const counts = await sequelize.transaction(async (transaction) => {
    // Сэргээсний дараа хуучин бүх HR token хүчингүй болно: version-ийг одоогийн болон нөөцийнхөөс их болгоно
    const current = new Map((await Company.findAll({ attributes: ['id', 'tokenVersion'], transaction }))
      .map((c) => [c.id, c.tokenVersion]));

    const tables = TABLES.map(([, Model]) => `"${Model.getTableName()}"`).join(', ');
    await sequelize.query(`TRUNCATE ${tables} RESTART IDENTITY`, { transaction });

    const result = {};
    for (const [name, Model] of TABLES) {
      let rows = body.data[name];
      if (Model === Company) {
        rows = rows.map((c) => ({
          ...c, tokenVersion: Math.max(current.get(c.id) ?? 0, Number(c.tokenVersion) || 0) + 1,
        }));
      }
      // hooks: false → Due-ийн dueDate-г дахин тооцохгүй, нөөцийнхөөрөө үлдээнэ
      await Model.bulkCreate(rows, { transaction, hooks: false, validate: false });
      // id-тай оруулсан тул sequence-ийг хамгийн их id руу шилжүүлнэ
      const table = Model.getTableName();
      await sequelize.query(
        `SELECT setval(pg_get_serial_sequence('"${table}"', 'id'), COALESCE((SELECT MAX(id) FROM "${table}"), 0) + 1, false)`,
        { transaction },
      );
      result[name] = rows.length;
    }
    return result;
  });

  res.json({ message: 'Нөөцөөс сэргээгдлээ.', counts });
});

module.exports = router;
