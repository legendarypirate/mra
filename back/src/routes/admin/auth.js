const router = require('express').Router();
const { Admin } = require('../../models');
const { login } = require('../../services/auth');
const { requireAdmin } = require('../../middleware/auth');
const loginLimit = require('../../middleware/loginLimit');

router.post('/login', loginLimit(), async (req, res) => {
  const { token, user } = await login(Admin, 'admin', req.body, 'Нэвтрэх нэр эсвэл нууц үг буруу байна.');
  res.json({ token, admin: user });
});

router.get('/me', requireAdmin, (req, res) => res.json(req.admin));

module.exports = router;
