import 'models.dart';

const _companySeed = [
  ['c1', 'Үлэмжийн Зам ХХК', 'ulemjiin.hr', '123456'],
  ['c2', 'ЗЗБ ХХК', 'zzb.hr', '123456'],
  ['c3', 'Билэгт зам ХХК', 'bilegt.hr', '123456'],
  ['c4', 'Аварга зам ХХК', 'avarga.hr', '123456'],
  ['c5', 'Үйлсийн зам ХХК', 'uilsiin.hr', '123456'],
  ['c6', 'Ар Си Эс Си ХХК', 'rcsc.hr', '123456'],
  ['c7', 'Мөнхөд ашдын зам ХХК', 'munkhud.hr', '123456'],
  ['c8', 'Мегатитан ХХК', 'megatitan.hr', '123456'],
  ['c9', 'Засмал зам ХХК', 'zasmal.hr', '123456'],
  ['c10', 'Нано Экологи ХХК', 'nano.hr', '123456'],
  ['c11', 'Туулын гүүр далай ХХК', 'tuul.hr', '123456'],
  ['c12', 'Баткубик ХХК', 'batkubik.hr', '123456'],
  ['c13', 'ЗГБ холдинг ХХК', 'zgb.hr', '123456'],
  ['c14', 'Тотал инж ХХК', 'total.hr', '123456'],
  ['c15', 'Монгол зам групп ХХК', 'mzgroup.hr', '123456'],
  ['c16', 'Хера экуймент ХХК', 'hera.hr', '123456'],
  ['c17', 'Анандын зам ХХК', 'anand.hr', '123456'],
  ['c18', 'Авто Зам ХК', 'autozam.hr', '123456'],
  ['c19', 'Борхойн Зам ХХК', 'borkhoi.hr', '123456'],
  ['c20', 'Хангайн Зам ХХК', 'khangai.hr', '123456'],
];

List<MraEvent> seedEvents() => [
  MraEvent(
    id: 'ev-sports',
    title: 'Авто замчдын спортын арга хэмжээ',
    subtitle: 'Биллиард · Дартс · Сагсан бөмбөг · Волейбол',
    category: 'sport',
    kind: 'sports',
    theme: 'sport',
    emoji: '🏆',
    date: '2026 оны тэмцээний улирал',
    venue: 'Зохион байгуулагч: МАЗХ',
    status: 'demo-open',
    summary:
        '2026 оны 4 төрлийн спортын арга хэмжээ: биллиард, дартс дууссан; сагс, волейболын багийн туршилтын бүртгэл нээлттэй.',
    details:
        'Спортын төрөл тус бүрийг сонгож мэдээлэл үзэх, HR эрхээр баг бүртгүүлэх, 2025 оны зоны оноо болон хасагдах шатны демо үр дүнг харах боломжтой.',
    requirements:
        'Сагсан бөмбөг, волейболын багийн бүртгэл бол прототип. Тэмцээний албан ёсны хугацаа, журмыг МАЗХ батална.',
    demo: true,
  ),
  MraEvent(
    id: 'ev-bauma',
    title: 'BAUMA CHINA 2026',
    subtitle: 'Shanghai Business & Industry Tour',
    category: 'travel',
    kind: 'travel',
    theme: 'expo',
    emoji: '🏗️',
    date: '2026.11.21–26',
    venue: 'Шанхай, БНХАУ',
    status: 'closed',
    summary:
        'Барилга, авто зам, хүнд машин механизмын шинэ техник, технологитой танилцах мэргэжлийн бизнес аялал.',
    details:
        'Монголын авто замчдын холбооны зохион байгуулсан 5 шөнө, 6 өдрийн аялал. bauma CHINA үзэсгэлэнд 2 өдөр оролцох, Шанхайн дэд бүтэц, бизнесийн туршлагатай танилцах хөтөлбөр багтсан. 2026.10.06-нд бүртгэл дүүрч хаагдсан тухай мэдээлэгдсэн.',
    requirements:
        '2026 оны гишүүнчлэлийн татвараа төлсөн МАЗХ-ны гишүүн байгууллага байх шаардлагатай. Албан ёсны бүртгэл хаагдсан.',
    source: 'https://www.ngos1.com/MN/Ulaanbaatar/1691860624362646/',
    requiresDues: true,
  ),
  MraEvent(
    id: 'ev-asphalt',
    title: 'World of Asphalt 2027',
    subtitle: 'Олон улсын авто замын үзэсгэлэн',
    category: 'travel',
    kind: 'travel',
    theme: 'road',
    emoji: '🌍',
    date: '2027 он',
    venue: 'Олон улсын арга хэмжээ',
    status: 'interest',
    summary:
        'МАЗХ-ны сайтад 2026.08.09-нд бүртгэл эхэлсэн тухай мэдээ нийтэлсэн.',
    details:
        'Олон улсын мэргэжлийн үзэсгэлэнд оролцохтой холбоотой мэдээлэл. Энэхүү демод компани оролцох сонирхлоо илэрхийлэх маягт илгээж болно. Энэ нь албан ёсны аяллын захиалга биш.',
    requirements:
        'Албан ёсны аяллын дэлгэрэнгүй нөхцөл, төлбөр, хуваарийг МАЗХ-аас лавлана уу.',
    source: 'https://mra.mn/',
  ),
  MraEvent(
    id: 'ev-roadexpo',
    title: 'ROAD EXPO MONGOLIA 2026',
    subtitle: 'Олон улсын үзэсгэлэн, бага хурал',
    category: 'expo',
    kind: 'expo',
    theme: 'road',
    emoji: '🛣️',
    date: '2026.04.08–09',
    venue: 'Мишээл Экспо, Улаанбаатар',
    status: 'completed',
    summary: 'Авто замын салбарын олон улсын үзэсгэлэн, бага хурал.',
    details:
        'МАЗХ-ны цахим сайтад 2026 оны 4-р сарын 8–9-нд зохион байгуулагдах тухай зарласан арга хэмжээ.',
    requirements: 'Арга хэмжээ дууссан.',
    source: 'https://mra.mn/',
  ),
  MraEvent(
    id: 'ev-training',
    title: 'Гэрээ ба арбитрын сургалт',
    subtitle: 'FORCE MAJEURE · HARDSHIP',
    category: 'training',
    kind: 'training',
    theme: 'study',
    emoji: '📚',
    date: '2026.09.23',
    venue: 'Улаанбаатар',
    status: 'completed',
    summary:
        'Гэрээний давагдашгүй хүчин зүйл, арбитрын маргааны талаар МҮХАҮТ-тай хамтарсан сургалт.',
    details:
        'Гэрээний харилцаан дахь гэнэтийн буюу давагдашгүй хүчин зүйл, хүндрэлтэй нөхцөл байдал болон дотоодын арбитрын ажиллагааны онцлогийг авч үзсэн сургалт.',
    requirements: 'Арга хэмжээ дууссан.',
    source: 'https://www.ngos1.com/MN/Ulaanbaatar/1691860624362646/',
  ),
  MraEvent(
    id: 'ev-honor',
    title: 'ХҮНДЭТ ДЭВТЭР — нэр дэвшүүлэх',
    subtitle: 'Салбарын шилдэг ажилтнаа тодорхойлох',
    category: 'other',
    kind: 'nomination',
    theme: 'study',
    emoji: '🏅',
    date: '2026.10.26 хүртэл',
    venue: 'МАЗХ',
    status: 'closed',
    summary:
        'Гишүүн байгууллагуудаас ажилтнуудаа нэр дэвшүүлэх материал хүлээн авах тухай зар.',
    details:
        'МАЗХ-ны нийтэлсэн мэдээллээр 2026.10.26-ны дотор материал хүлээн авсан.',
    requirements: 'Материал хүлээн авах хугацаа дууссан.',
    source: 'https://www.ngos1.com/MN/Ulaanbaatar/1691860624362646/',
  ),
];

List<Notice> seedNotices() => [
  Notice(
    id: 'no1',
    title: 'BAUMA CHINA 2026 — бүртгэл хаагдсан',
    body:
        '2026 оны 11-р сарын Шанхайн аяллын оролцогчдын бүртгэл 10-р сарын 6-нд дүүрч хаагдсан.',
    date: '2026.10.06',
    official: true,
  ),
  Notice(
    id: 'no2',
    title: 'Спорт 2026 — сагс, волейболын бүртгэл',
    body:
        'Биллиард, дартсын тэмцээн дууссан. Сагс, волейболын багийг HR эрхээр бүртгүүлэх демо нээлттэй. 2025 оны жишиг зон, оноо, bracket-ийг үзээрэй.',
    date: 'Демо',
    demo: true,
  ),
  Notice(
    id: 'no3',
    title: 'World of Asphalt 2027',
    body:
        'Холбооны сайтад World of Asphalt 2027 үзэсгэлэнд оролцогчдын бүртгэл эхэлсэн тухай мэдээлсэн.',
    date: '2026.08.09',
    official: true,
  ),
];

Map<String, SportInfo> seedSportInfo() => {
  'billiards': SportInfo(
    status: 'completed',
    date: 'Тэмцээн дууссан',
    venue: 'Байршил нийтлэгдээгүй',
  ),
  'darts': SportInfo(
    status: 'completed',
    date: 'Тэмцээн дууссан',
    venue: 'Байршил нийтлэгдээгүй',
  ),
  'basketball': SportInfo(
    status: 'open',
    date: 'Огноо зарлагдана',
    venue: 'Байршил зарлагдана',
  ),
  'volleyball': SportInfo(
    status: 'open',
    date: 'Огноо зарлагдана',
    venue: 'Байршил зарлагдана',
  ),
};

AppDb makeSeed() {
  final companies = [
    for (final row in _companySeed)
      Company(
        id: row[0],
        name: row[1],
        username: row[2],
        password: row[3],
        dues: row[0] == 'c1'
            ? {
                '2025': DuesEntry(
                  amount: 2200000,
                  status: 'paid',
                  paidDate: '2025-03-22',
                  reference: 'Демо төлөлт',
                ),
                '2026': DuesEntry(
                  amount: 2500000,
                  status: 'paid',
                  paidDate: '2026-03-18',
                  reference: 'Демо төлөлт',
                ),
                '2027': DuesEntry(
                  amount: 2800000,
                  status: 'unpaid',
                  dueDate: '2027-03-31',
                  reference: 'Демо нэхэмжлэх',
                ),
              }
            : {},
      ),
  ];
  return AppDb(
    events: seedEvents(),
    companies: companies,
    registrations: [],
    notices: seedNotices(),
    sportInfo: seedSportInfo(),
    sportMatches: {
      'billiards': [],
      'darts': [],
      'basketball': [],
      'volleyball': [],
    },
  );
}
