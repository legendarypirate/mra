const { sequelize } = require('./models');

// Хүснэгтийн бүтцийг шинэчилнэ. Өгөгдөл нэмэхгүй; зөвхөн хуучин утгыг шинэ нэр рүү хөрвүүлнэ.
async function migrate() {
  await sequelize.sync({ alter: true });
  // Мэдэгдлийн хүрээ 'hr' → 'members' (MRA_Web_Admin_v12.html). Дахин ажиллуулахад юу ч өөрчлөхгүй.
  const [, result] = await sequelize.query("UPDATE notices SET audience = 'members' WHERE audience = 'hr'");
  if (result.rowCount) console.log(`Мэдэгдэл: ${result.rowCount} мөрийн audience 'hr' → 'members'`);
}

migrate()
  .then(() => console.log(`Хүснэгтийн бүтэц шинэчлэгдлээ: ${sequelize.config.database}`))
  .catch((err) => {
    console.error('Migrate алдаа:', err);
    process.exitCode = 1;
  })
  .finally(() => sequelize.close());
