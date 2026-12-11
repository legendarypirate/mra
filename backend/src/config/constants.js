// app/lib/models.dart болон app/lib/app_state.dart-аас авсан утгууд
module.exports = {
  ADMIN_ROLES: ['superadmin', 'staff'],
  DUE_STATUSES: ['unset', 'unpaid', 'pending', 'paid'],
  // MRA_Web_Admin_v12.html feeLabel()
  DUE_STATUS_LABELS: { paid: 'Баталгаажсан', pending: 'Хянаж байна', unpaid: 'Төлөөгүй', unset: 'Төлөв тодорхойгүй' },
  // MRA_Web_Admin_v12.html ANNUAL_FEE_MNT: бүх гишүүнд ижил жилийн татвар
  ANNUAL_FEE_MNT: 2500000,
  EVENT_CATEGORIES: ['sport', 'travel', 'training', 'expo', 'other'],
  EVENT_STATUSES: ['demo-open', 'open', 'interest', 'upcoming', 'closed', 'completed'],
  // canRegister()
  REGISTRABLE_STATUSES: ['demo-open', 'open', 'interest'],
  // public: бүгдэд, members: зөвхөн нэвтэрсэн гишүүн (HR)
  AUDIENCES: ['public', 'members'],
  REG_STATUSES: ['pending', 'approved', 'rejected'],
  REG_STATUS_LABELS: { pending: 'Хүлээгдэж буй', approved: 'Батлагдсан', rejected: 'Татгалзсан' },
  SPORT_KINDS: ['billiards', 'darts', 'basketball', 'volleyball'],
  // registerBlockReason(): зөвхөн эдгээр спортод баг бүртгэнэ
  TEAM_SPORT_KINDS: ['basketball', 'volleyball'],
  SPORT_NAMES: { billiards: 'Биллиард', darts: 'Дартс', basketball: 'Сагсан бөмбөг', volleyball: 'Волейбол' },
  // sportTypes[].state: SportInfo мөр байхгүй үед хэрэглэнэ
  SPORT_DEFAULT_STATUS: { billiards: 'completed', darts: 'completed', basketball: 'open', volleyball: 'open' },
  MATCH_STAGES: ['zones', 'quarter', 'semi', 'final'],
  SPORT_GENDERS: ['Эрэгтэй', 'Эмэгтэй', 'Холимог'],
  OTHER_GENDERS: ['Оролцогч', 'Сонирхол'],
};
