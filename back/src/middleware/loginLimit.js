const { rateLimit, ipKeyGenerator } = require('express-rate-limit');

// IP + нэвтрэх нэр тус бүрд 15 минутад 10 буруу оролдлого. Амжилттай нэвтрэлт тоологдохгүй.
// Тоолуур санах ойд байна: сервер дахин асахад тэглэгдэнэ.
module.exports = () => rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  skipSuccessfulRequests: true,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  // services/auth.js-тэй ижил: зай, том жижиг үсгээр хязгаарыг тойрохгүй
  keyGenerator: (req) => {
    const username = String(req.body?.username ?? '').trim().toLowerCase().slice(0, 255);
    return `${ipKeyGenerator(req.ip)}|${username}`;
  },
  handler: (req, res) => {
    res.status(429).json({ message: 'Нэвтрэх оролдлого хэт олон байна. 15 минутын дараа дахин оролдоно уу.' });
  },
});
