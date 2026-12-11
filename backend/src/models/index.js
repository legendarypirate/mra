const sequelize = require('../config/database');
const Admin = require('./Admin');
const Company = require('./Company');
const Due = require('./Due');
const Event = require('./Event');
const Notice = require('./Notice');
const Registration = require('./Registration');
const SportInfo = require('./SportInfo');
const SportMatch = require('./SportMatch');

const link = (name, onDelete) => ({ foreignKey: { name, allowNull: false }, onDelete });

Company.hasMany(Due, { as: 'dues', ...link('companyId', 'CASCADE') });
Due.belongsTo(Company, { as: 'company', ...link('companyId', 'CASCADE') });

Company.hasMany(Registration, { as: 'registrations', ...link('companyId', 'RESTRICT') });
Registration.belongsTo(Company, { as: 'company', ...link('companyId', 'RESTRICT') });

Event.hasMany(Registration, { as: 'registrations', ...link('eventId', 'RESTRICT') });
Registration.belongsTo(Event, { as: 'event', ...link('eventId', 'RESTRICT') });

// SportInfo ба SportMatch нь (sportKind, year) хосоор холбогдоно; тусдаа FK байхгүй.
// Тоглолтод орсон багийн бүртгэлийг устгахгүй (RESTRICT → 409).
const team = (name) => ({ foreignKey: { name, allowNull: true }, onDelete: 'RESTRICT' });
SportMatch.belongsTo(Registration, { as: 'teamAReg', ...team('teamARegId') });
SportMatch.belongsTo(Registration, { as: 'teamBReg', ...team('teamBRegId') });

module.exports = { sequelize, Admin, Company, Due, Event, Notice, Registration, SportInfo, SportMatch };
