const { sequelize } = require('./models');

// Зөвхөн хүснэгтийн бүтцийг шинэчилнэ. Өгөгдөл нэмэхгүй.
sequelize.sync({ alter: true })
  .then(() => console.log(`Хүснэгтийн бүтэц шинэчлэгдлээ: ${sequelize.config.database}`))
  .catch((err) => {
    console.error('Migrate алдаа:', err);
    process.exitCode = 1;
  })
  .finally(() => sequelize.close());
