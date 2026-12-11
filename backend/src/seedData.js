// app/lib/seed.dart-ийн хуулбар өгөгдөл
// [нэр, username, нууц үг]
const companies = [
  ['Үлэмжийн Зам ХХК', 'ulemjiin.hr', '123456'],
  ['ЗЗБ ХХК', 'zzb.hr', '123456'],
  ['Билэгт зам ХХК', 'bilegt.hr', '123456'],
  ['Аварга зам ХХК', 'avarga.hr', '123456'],
  ['Үйлсийн зам ХХК', 'uilsiin.hr', '123456'],
  ['Ар Си Эс Си ХХК', 'rcsc.hr', '123456'],
  ['Мөнхөд ашдын зам ХХК', 'munkhud.hr', '123456'],
  ['Мегатитан ХХК', 'megatitan.hr', '123456'],
  ['Засмал зам ХХК', 'zasmal.hr', '123456'],
  ['Нано Экологи ХХК', 'nano.hr', '123456'],
  ['Туулын гүүр далай ХХК', 'tuul.hr', '123456'],
  ['Баткубик ХХК', 'batkubik.hr', '123456'],
  ['ЗГБ холдинг ХХК', 'zgb.hr', '123456'],
  ['Тотал инж ХХК', 'total.hr', '123456'],
  ['Монгол зам групп ХХК', 'mzgroup.hr', '123456'],
  ['Хера экуймент ХХК', 'hera.hr', '123456'],
  ['Анандын зам ХХК', 'anand.hr', '123456'],
  ['Авто Зам ХК', 'autozam.hr', '123456'],
  ['Борхойн Зам ХХК', 'borkhoi.hr', '123456'],
  ['Хангайн Зам ХХК', 'khangai.hr', '123456'],
];

// Зөвхөн эхний компанид (Үлэмжийн Зам) татвар бий. MRA_Web_Admin_v12.html makeSeed(): бүгд 2,500,000 ₮,
// dueDate-г төлсөн огнооноос автоматаар тооцно (models/Due.js). Бусад компани/он 'unset' гэж гарна.
const dues = {
  'ulemjiin.hr': [
    { year: 2025, amount: 2500000, status: 'paid', paidDate: '2025-03-22', reference: 'Демо төлөлт' },
    { year: 2026, amount: 2500000, status: 'paid', paidDate: '2026-03-18', reference: 'Демо төлөлт' },
    { year: 2027, amount: 2500000, status: 'unpaid', reference: 'Демо нэхэмжлэх' },
  ],
};

const events = [
  {
    code: 'ev-sports',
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
  },
  {
    code: 'ev-bauma',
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
  },
  {
    code: 'ev-asphalt',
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
  },
  {
    code: 'ev-roadexpo',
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
  },
  {
    code: 'ev-training',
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
  },
  {
    code: 'ev-honor',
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
  },
];

const notices = [
  {
    code: 'no1',
    title: 'BAUMA CHINA 2026 — бүртгэл хаагдсан',
    body:
        '2026 оны 11-р сарын Шанхайн аяллын оролцогчдын бүртгэл 10-р сарын 6-нд дүүрч хаагдсан.',
    date: '2026.10.06',
    official: true,
  },
  {
    code: 'no2',
    title: 'Спорт 2026 — сагс, волейболын бүртгэл',
    body:
        'Биллиард, дартсын тэмцээн дууссан. Сагс, волейболын багийг HR эрхээр бүртгүүлэх демо нээлттэй. 2025 оны жишиг зон, оноо, bracket-ийг үзээрэй.',
    date: 'Демо',
  },
  {
    code: 'no3',
    title: 'World of Asphalt 2027',
    body:
        'Холбооны сайтад World of Asphalt 2027 үзэсгэлэнд оролцогчдын бүртгэл эхэлсэн тухай мэдээлсэн.',
    date: '2026.08.09',
    official: true,
  },
];

const sportInfo = [
  { sportKind: 'billiards', year: 2026, status: 'completed', date: 'Тэмцээн дууссан', venue: 'Байршил нийтлэгдээгүй' },
  { sportKind: 'darts', year: 2026, status: 'completed', date: 'Тэмцээн дууссан', venue: 'Байршил нийтлэгдээгүй' },
  { sportKind: 'basketball', year: 2026, status: 'open', date: 'Огноо зарлагдана', venue: 'Байршил зарлагдана' },
  { sportKind: 'volleyball', year: 2026, status: 'open', date: 'Огноо зарлагдана', venue: 'Байршил зарлагдана' },
];

// app/lib/seed.dart-д тоглолт байхгүй (бүх жагсаалт хоосон)
const matches = [];

module.exports = { companies, dues, events, notices, sportInfo, matches };
