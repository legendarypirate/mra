const router = require('express').Router();
const { bad } = require('../../services/errors');
const { validate, passwordRule } = require('../../services/validate');

router.put('/password', async (req, res) => {
  const { currentPassword, newPassword } = validate(req.body, {
    currentPassword: { label: 'Одоогийн нууц үг', required: true, raw: true },
    newPassword: { ...passwordRule, label: 'Шинэ нууц үг', min: 8 },
  });
  // 401 биш 400: 401 нь админ панелийг системээс гаргадаг
  if (!await req.admin.checkPassword(currentPassword)) throw bad('Одоогийн нууц үг буруу байна.');
  if (currentPassword === newPassword) throw bad('Шинэ нууц үг одоогийнхоос өөр байх ёстой.');
  await req.admin.setPassword(newPassword);
  await req.admin.save();
  res.json({ message: 'Нууц үг солигдлоо.' });
});

module.exports = router;
