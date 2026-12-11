const router = require('express').Router();
const { Event, Registration } = require('../../models');
const { EVENT_CATEGORIES, EVENT_STATUSES } = require('../../config/constants');
const { receive, saveImage, removeImage } = require('../../middleware/upload');
const { conflict } = require('../../services/errors');
const { validate, queryEnum, searchWhere, paginate, findOr404 } = require('../../services/validate');

const schema = {
  title: { label: 'Гарчиг', required: true },
  subtitle: { label: 'Дэд гарчиг' },
  category: { label: 'Ангилал', enum: EVENT_CATEGORIES, required: true },
  kind: { label: 'Төрөл' },
  date: { label: 'Огноо' },
  venue: { label: 'Байршил' },
  status: { label: 'Төлөв', enum: EVENT_STATUSES },
  summary: { label: 'Товч', long: true },
  details: { label: 'Дэлгэрэнгүй', long: true },
  requirements: { label: 'Шаардлага', long: true },
  source: { label: 'Эх сурвалж', type: 'https', max: 2000 },
  demo: { label: 'Демо', type: 'bool' },
  requiresDues: { label: 'Татвар шаардах', type: 'bool' },
  sortOrder: { label: 'Дараалал', type: 'int' },
};

// MRA_Web_Admin_v12.html eventForm: загвар, эможиг ангилал + төрлөөс гаргана (гараар өгөхгүй)
function look(category, kind) {
  const theme = kind === 'sports' ? 'sport'
    : kind === 'basketball' ? 'ball'
      : kind === 'volleyball' ? 'volley'
        : category === 'training' ? 'study'
          : category === 'travel' ? 'expo'
            : 'road';
  const emoji = kind === 'sports' ? '🏆'
    : kind === 'billiards' ? '🎱'
      : kind === 'darts' ? '🎯'
        : kind === 'basketball' ? '🏀'
          : kind === 'volleyball' ? '🏐'
            : category === 'training' ? '📚'
              : category === 'travel' ? '✈️'
                : category === 'expo' ? '🛣️'
                  : '📣';
  return { theme, emoji };
}

router.get('/', async (req, res) => {
  const category = queryEnum(req, 'category', EVENT_CATEGORIES);
  const status = queryEnum(req, 'status', EVENT_STATUSES);
  res.json(await paginate(Event, req, {
    where: { ...searchWhere(req, ['title', 'subtitle', 'date', 'venue']), ...(category && { category }), ...(status && { status }) },
    order: [['sortOrder', 'ASC'], ['id', 'ASC']],
  }));
});

router.get('/:id', async (req, res) => res.json(await findOr404(Event, req.params.id)));

router.post('/', async (req, res) => {
  const data = validate(req.body, schema);
  res.status(201).json(await Event.create({
    // HTML шиг: товч тайлбар өгөөгүй бол дэд гарчгийг ашиглана
    summary: data.subtitle ?? '',
    ...data,
    ...look(data.category, data.kind ?? ''),
  }));
});

// Ангилал эсвэл төрлийг өөрчилсөн үед л загвар/эможиг дахин гаргана; seed-ийн гар утгыг хадгална
router.put('/:id', async (req, res) => {
  const event = await findOr404(Event, req.params.id);
  const data = validate(req.body, schema, { partial: true });
  const recompute = 'category' in data || 'kind' in data;
  res.json(await event.update({
    ...data,
    ...(recompute && look(data.category ?? event.category, data.kind ?? event.kind)),
  }));
});

router.delete('/:id', async (req, res) => {
  const event = await findOr404(Event, req.params.id);
  if (await Registration.count({ where: { eventId: event.id } })) {
    throw conflict('Бүртгэлтэй арга хэмжээг устгах боломжгүй. Төлөвийг нь хаана уу.');
  }
  await event.destroy();
  await removeImage(event.image);
  res.json({ message: 'Арга хэмжээ устгагдлаа.' });
});

router.post('/:id/image', receive, async (req, res) => {
  const event = await findOr404(Event, req.params.id);
  const old = event.image;
  await event.update({ image: await saveImage(req.file) });
  await removeImage(old);
  res.json(event);
});

router.delete('/:id/image', async (req, res) => {
  const event = await findOr404(Event, req.params.id);
  const old = event.image;
  await event.update({ image: '' });
  await removeImage(old);
  res.json(event);
});

module.exports = router;
