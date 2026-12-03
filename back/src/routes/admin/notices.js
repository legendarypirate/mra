const router = require('express').Router();
const { Notice } = require('../../models');
const { AUDIENCES } = require('../../config/constants');
const { validate, queryEnum, searchWhere, paginate, findOr404 } = require('../../services/validate');

const schema = {
  title: { label: 'Гарчиг', required: true },
  body: { label: 'Агуулга', long: true, required: true },
  date: { label: 'Огноо' },
  audience: { label: 'Хүлээн авагч', enum: AUDIENCES },
  official: { label: 'Албан ёсны', type: 'bool' },
  published: { label: 'Нийтэлсэн', type: 'bool' },
};

router.get('/', async (req, res) => {
  const audience = queryEnum(req, 'audience', AUDIENCES);
  const published = queryEnum(req, 'published', ['true', 'false']);
  res.json(await paginate(Notice, req, {
    where: {
      ...searchWhere(req, ['title', 'body']),
      ...(audience && { audience }),
      ...(published && { published: published === 'true' }),
    },
    order: [['id', 'DESC']],
  }));
});

router.get('/:id', async (req, res) => res.json(await findOr404(Notice, req.params.id)));

router.post('/', async (req, res) => {
  res.status(201).json(await Notice.create(validate(req.body, schema)));
});

router.put('/:id', async (req, res) => {
  const notice = await findOr404(Notice, req.params.id);
  res.json(await notice.update(validate(req.body, schema, { partial: true })));
});

router.delete('/:id', async (req, res) => {
  await (await findOr404(Notice, req.params.id)).destroy();
  res.json({ message: 'Мэдээ устгагдлаа.' });
});

module.exports = router;
