const router = require('express').Router();
const { Due, Event, Registration } = require('../../models');
const { REGISTRABLE_STATUSES } = require('../../config/constants');
const { duesForYear } = require('../../services/dues');
const { queryYear } = require('../../services/validate');

// MRA_Web_Admin_v12.html adminStats() + adminOverview()
router.get('/', async (req, res) => {
  const year = queryYear(req, new Date().getFullYear());
  const [dues, events, openEvents, pendingRegistrations, pendingReceipts] = await Promise.all([
    duesForYear(year),
    Event.count(),
    Event.count({ where: { status: REGISTRABLE_STATUSES } }),
    Registration.count({ where: { status: 'pending' } }),
    Due.count({ where: { status: 'pending' } }),
  ]);
  const paid = dues.filter((d) => d.status === 'paid');
  res.json({
    year,
    companies: dues.length,
    events,
    openEvents,
    pendingRegistrations,
    pendingReceipts,
    paidCount: paid.length,
    duesCollected: paid.reduce((sum, d) => sum + d.amount, 0),
    // HTML: status === 'unpaid' (unset-ийг оруулахгүй)
    unpaid: dues
      .filter((d) => d.status === 'unpaid')
      .map((d) => ({ companyId: d.companyId, name: d.company.name, amount: d.amount, dueDate: d.dueDate })),
  });
});

module.exports = router;
