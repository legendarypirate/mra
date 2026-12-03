const bcrypt = require('bcryptjs');

// Admin болон Company хоёрын нийтлэг зүйл: username, нууц үг, hash нуух
exports.usernameField = (DataTypes) => ({
  type: DataTypes.STRING,
  allowNull: false,
  set(value) {
    this.setDataValue('username', String(value).trim().toLowerCase());
  },
});

exports.addPassword = (Model) => {
  Model.prototype.setPassword = async function (plain) {
    this.passwordHash = await bcrypt.hash(plain, 10);
  };
  Model.prototype.checkPassword = function (plain) {
    return bcrypt.compare(plain, this.passwordHash);
  };
  Model.prototype.toJSON = function () {
    const data = { ...this.get({ plain: true }) };
    delete data.passwordHash;
    return data;
  };
};
