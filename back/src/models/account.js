const bcrypt = require('bcryptjs');

// Admin болон Company хоёрын нийтлэг зүйл: username, нууц үг, hash нуух
exports.usernameField = (DataTypes) => ({
  type: DataTypes.STRING,
  allowNull: false,
  set(value) {
    this.setDataValue('username', String(value).trim().toLowerCase());
  },
});

// JWT дотор хадгалагдана. Нэмэгдмэгц өмнөх бүх token хүчингүй болно.
exports.tokenVersionField = (DataTypes) => ({ type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 });

exports.addPassword = (Model) => {
  // Нууц үг солих/шинэчлэх эсвэл идэвхгүй болгох бүрд, аль замаас ч өөрчилсөн бай
  Model.beforeUpdate((user) => {
    if (user.changed('passwordHash') || (user.changed('active') && !user.active)) {
      user.tokenVersion = user.previous('tokenVersion') + 1;
    }
  });
  Model.prototype.setPassword = async function (plain) {
    this.passwordHash = await bcrypt.hash(plain, 10);
  };
  Model.prototype.checkPassword = function (plain) {
    return bcrypt.compare(plain, this.passwordHash);
  };
  Model.prototype.toJSON = function () {
    const data = { ...this.get({ plain: true }) };
    delete data.passwordHash;
    delete data.tokenVersion;
    return data;
  };
};
