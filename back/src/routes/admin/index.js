const router = require('express').Router();
const { requireAdmin, requireSuperadmin } = require('../../middleware/auth');

router.use('/auth', require('./auth'));
router.use(requireAdmin);
router.use('/me', require('./me'));
router.use('/dashboard', require('./dashboard'));
router.use('/companies', require('./companies'));
router.use('/dues', require('./dues'));
router.use('/events', require('./events'));
router.use('/registrations', require('./registrations'));
router.use('/notices', require('./notices'));
router.use('/sports', require('./sports'));
router.use('/admins', requireSuperadmin, require('./admins'));

module.exports = router;
