const express = require('express');
const cors = require('cors');
const { port, jwtSecret, trustProxy, uploadDir, corsOrigins } = require('./config/env');
const sequelize = require('./config/database');

if (!jwtSecret) {
  console.error('JWT_SECRET тохируулаагүй байна. backend/.env файлаа шалгана уу.');
  process.exit(1);
}

const app = express();
app.disable('x-powered-by');
app.set('trust proxy', trustProxy);
app.use(cors({ origin: corsOrigins.length ? corsOrigins : true }));
// Нөөц сэргээх замд том файл ирнэ: тэр router админ эрх шалгасны дараа өөрийн (том) хязгаартай уншина
const json = express.json({ limit: '1mb' });
app.use((req, res, next) => (req.path === '/api/admin/backup/import' ? next() : json(req, res, next)));

app.use('/uploads', express.static(uploadDir, {
  index: false,
  setHeaders: (res) => {
    res.set('X-Content-Type-Options', 'nosniff');
  },
}));
app.get('/api/health', (req, res) => res.json({ ok: true }));
app.use('/api/admin', require('./routes/admin'));
app.use('/api/app', require('./routes/app'));
app.use((req, res) => res.status(404).json({ message: 'Ийм хаяг олдсонгүй.' }));
app.use(require('./middleware/errors'));

async function start() {
  await sequelize.authenticate();
  const server = app.listen(port, (err) => {
    if (err) {
      console.error('Сервер асаж чадсангүй:', err.message);
      process.exit(1);
    }
    console.log(`MRA Connect API: http://localhost:${port}`);
  });
  const stop = () => server.close(() => sequelize.close().then(() => process.exit(0)));
  process.on('SIGTERM', stop);
  process.on('SIGINT', stop);
}

start().catch((err) => {
  console.error('Өгөгдлийн сантай холбогдож чадсангүй:', err.message);
  process.exit(1);
});
