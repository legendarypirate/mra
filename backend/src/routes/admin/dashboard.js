const router = require('express').Router();
const { Company, Due, Event, Registration } = require('../../models');
const { REGISTRABLE_STATUSES } = require('../../config/constants');
const { queryYear } = require('../../services/validate');

router.get('/', async (req, res) => {
  const year = queryYear(req, new Date().getFullYear());
  const [companies, openEvents, pendingRegistrations, pendingReceipts, collected] = await Promise.all([
    Company.count(),
    Event.count({ where: { status: REGISTRABLE_STATUSES } }),
    Registration.count({ where: { status: 'pending' } }),
    Due.count({ where: { status: 'pending' } }),
    Due.sum('amount', { where: { status: 'paid', year } }),
  ]);
  res.json({ year, companies, openEvents, pendingRegistrations, pendingReceipts, duesCollected: Number(collected || 0) });
});

module.exports = router;
