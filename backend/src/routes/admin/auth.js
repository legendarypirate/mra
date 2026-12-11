const router = require('express').Router();
const { Admin } = require('../../models');
const { login } = require('../../services/auth');
const { requireAdmin } = require('../../middleware/auth');
const loginLimit = require('../../middleware/loginLimit');

// /api/admin/login болон /api/admin/auth/login хоёулаа энийг хэрэглэнэ (нэг тоолууртай)
const loginHandler = [loginLimit(), async (req, res) => {
  const { token, user } = await login(Admin, 'admin', req.body, 'Нэвтрэх нэр эсвэл нууц үг буруу байна.');
  res.json({ token, admin: user });
}];

router.post('/login', ...loginHandler);

router.get('/me', requireAdmin, (req, res) => res.json(req.admin));

module.exports = router;
module.exports.loginHandler = loginHandler;
