const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { jwtSecret } = require('../config/env');
const { ApiError } = require('./errors');
const { validate } = require('./validate');

// Хэрэглэгч олдоогүй үед ч bcrypt ажиллуулж, хариу өгөх хугацааг ижил болгоно
const DUMMY_HASH = bcrypt.hashSync('no-such-user', 10);

const signToken = (user, type) => jwt.sign({ id: user.id, type, v: user.tokenVersion }, jwtSecret, { algorithm: 'HS256', expiresIn: '7d' });

function verifyToken(token, type) {
  try {
    const payload = jwt.verify(token, jwtSecret, { algorithms: ['HS256'] });
    return payload.type === type ? payload : null;
  } catch {
    return null;
  }
}

async function login(Model, type, body, failMessage) {
  const { username, password } = validate(body, {
    username: { label: 'Нэвтрэх нэр', required: true },
    password: { label: 'Нууц үг', required: true, raw: true },
  });
  const user = await Model.findOne({ where: { username: username.toLowerCase() } });
  const ok = user ? await user.checkPassword(password) : await bcrypt.compare(password, DUMMY_HASH);
  if (!user || !ok) throw new ApiError(401, failMessage);
  if (!user.active) throw new ApiError(403, 'Таны эрх идэвхгүй байна. МАЗХ-той холбогдоно уу.');
  return { token: signToken(user, type), user };
}

module.exports = { login, signToken, verifyToken };
