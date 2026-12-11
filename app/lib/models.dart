// /api/app-ийн JSON-оос үүсгэсэн загварууд. Талбарын нэр сервертэй адил.

Map<String, dynamic> asMap(dynamic value) => value is Map<String, dynamic>
    ? value
    : Map<String, dynamic>.from(value as Map);

List<Map<String, dynamic>> asList(dynamic value) => [
  for (final item in (value is List ? value : const [])) asMap(item),
];

String _s(dynamic v, [String fallback = '']) => v == null ? fallback : '$v';

int _i(dynamic v, [int fallback = 0]) => v is int
    ? v
    : (v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? fallback);

int? _iOrNull(dynamic v) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('${v ?? ''}'));

num _n(dynamic v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);

class Player {
  String name;
  String sub;
  Player({this.name = '', this.sub = ''});

  Map<String, dynamic> toJson() => {'name': name, 'sub': sub};

  factory Player.fromJson(Map<String, dynamic>? json) =>
      Player(name: _s(json?['name']), sub: _s(json?['sub']));

  Player copy() => Player(name: name, sub: sub);
}

class DuesEntry {
  final int year;
  final num amount;
  final String status;
  final String reference;
  final String paidDate;
  final String dueDate;

  const DuesEntry({
    required this.year,
    this.amount = 0,
    this.status = 'unset',
    this.reference = '',
    this.paidDate = '',
    this.dueDate = '',
  });

  factory DuesEntry.fromJson(Map<String, dynamic> json) => DuesEntry(
    year: _i(json['year']),
    amount: _n(json['amount']),
    status: _s(json['status'], 'unset'),
    reference: _s(json['reference']),
    paidDate: _s(json['paidDate']),
    dueDate: _s(json['dueDate']),
  );
}

class Company {
  final int id;
  final String name;
  final String username;
  final String contact;
  final String email;

  const Company({
    required this.id,
    required this.name,
    this.username = '',
    this.contact = '',
    this.email = '',
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: _i(json['id']),
    name: _s(json['name']),
    username: _s(json['username']),
    contact: _s(json['contact']),
    email: _s(json['email']),
  );
}

class MraEvent {
  final int id;
  final String code;
  final String title;
  final String subtitle;
  final String category;
  final String kind;
  final String theme;
  final String emoji;
  final String date;
  final String venue;
  final String status;
  final String summary;
  final String details;
  final String requirements;
  final String source;
  final String image;
  final bool demo;
  final bool requiresDues;

  const MraEvent({
    required this.id,
    required this.title,
    this.code = '',
    this.subtitle = '',
    this.category = 'other',
    this.kind = '',
    this.theme = '',
    this.emoji = '',
    this.date = '',
    this.venue = '',
    this.status = 'upcoming',
    this.summary = '',
    this.details = '',
    this.requirements = '',
    this.source = '',
    this.image = '',
    this.demo = false,
    this.requiresDues = false,
  });

  /// Спортын нэгдсэн арга хэмжээ (4 спорт, багийн бүртгэл, тоглолт)
  bool get isSports => kind == 'sports';

  factory MraEvent.fromJson(Map<String, dynamic> json) => MraEvent(
    id: _i(json['id']),
    code: _s(json['code']),
    title: _s(json['title']),
    subtitle: _s(json['subtitle']),
    category: _s(json['category'], 'other'),
    kind: _s(json['kind']),
    theme: _s(json['theme']),
    emoji: _s(json['emoji']),
    date: _s(json['date']),
    venue: _s(json['venue']),
    status: _s(json['status'], 'upcoming'),
    summary: _s(json['summary']),
    details: _s(json['details']),
    requirements: _s(json['requirements']),
    source: _s(json['source']),
    image: _s(json['image']),
    demo: json['demo'] == true,
    requiresDues: json['requiresDues'] == true,
  );
}

class Notice {
  final int id;
  final String title;
  final String body;
  final String date;
  final String audience;
  final bool official;
  final bool demo;

  const Notice({
    required this.id,
    required this.title,
    this.body = '',
    this.date = '',
    this.audience = 'public',
    this.official = false,
    this.demo = false,
  });

  factory Notice.fromJson(Map<String, dynamic> json) => Notice(
    id: _i(json['id']),
    title: _s(json['title']),
    body: _s(json['body']),
    date: _s(json['date']),
    audience: _s(json['audience'], 'public'),
    official: json['official'] == true,
    demo: json['demo'] == true,
  );
}

class Registration {
  final int id;
  final int eventId;
  final String eventTitle;
  final String eventKind;
  final String status;
  final String teamName;
  final String gender;
  final String captain;
  final String phone;
  final String note;
  final List<Player> players;
  final String? sportKind;
  final int? sportYear;
  final String adminNote;
  final String createdAt;

  const Registration({
    required this.id,
    required this.eventId,
    this.eventTitle = '',
    this.eventKind = '',
    this.status = 'pending',
    this.teamName = '',
    this.gender = '',
    this.captain = '',
    this.phone = '',
    this.note = '',
    this.players = const [],
    this.sportKind,
    this.sportYear,
    this.adminNote = '',
    this.createdAt = '',
  });

  factory Registration.fromJson(Map<String, dynamic> json) {
    final event = json['event'] is Map ? asMap(json['event']) : null;
    final created = DateTime.tryParse(_s(json['createdAt']));
    return Registration(
      id: _i(json['id']),
      eventId: _i(json['eventId']),
      eventTitle: _s(event?['title']),
      eventKind: _s(event?['kind']),
      status: _s(json['status'], 'pending'),
      teamName: _s(json['teamName']),
      gender: _s(json['gender']),
      captain: _s(json['captain']),
      phone: _s(json['phone']),
      note: _s(json['note']),
      players: [for (final p in asList(json['players'])) Player.fromJson(p)],
      sportKind: json['sportKind'] == null ? null : _s(json['sportKind']),
      sportYear: _iOrNull(json['sportYear']),
      adminNote: _s(json['adminNote']),
      createdAt: created == null ? '' : mnDate(created.toLocal()),
    );
  }
}

class SportMatch {
  final int id;
  final String stage;
  final String zone;
  final String teamA;
  final String teamB;
  final num scoreA;
  final num scoreB;
  final String when;

  const SportMatch({
    required this.id,
    this.stage = 'zones',
    this.zone = 'A',
    this.teamA = '',
    this.teamB = '',
    this.scoreA = 0,
    this.scoreB = 0,
    this.when = '',
  });

  factory SportMatch.fromJson(Map<String, dynamic> json) => SportMatch(
    id: _i(json['id']),
    stage: _s(json['stage'], 'zones'),
    zone: _s(json['zone'], 'A'),
    teamA: _s(json['teamA']),
    teamB: _s(json['teamB']),
    scoreA: _n(json['scoreA']),
    scoreB: _n(json['scoreB']),
    when: _s(json['when']),
  );
}

class SportInfo {
  final String status;
  final String date;
  final String venue;
  const SportInfo({
    this.status = 'completed',
    this.date = 'Огноо зарлагдана',
    this.venue = 'Байршил зарлагдана',
  });

  factory SportInfo.fromJson(Map<String, dynamic>? json) => SportInfo(
    status: _s(json?['status'], 'completed'),
    date: _s(json?['date'], 'Огноо зарлагдана'),
    venue: _s(json?['venue'], 'Байршил зарлагдана'),
  );
}

/// GET /sports/:kind?year= хариу
class SportSeason {
  final SportInfo info;
  final List<SportMatch> matches;
  const SportSeason({required this.info, required this.matches});

  factory SportSeason.fromJson(Map<String, dynamic> json) => SportSeason(
    info: SportInfo.fromJson(json['info'] is Map ? asMap(json['info']) : null),
    matches: [for (final m in asList(json['matches'])) SportMatch.fromJson(m)],
  );
}

/// Спортын 4 төрөл: серверийн SPORT_KINDS / SPORT_NAMES-тэй ижил
class SportType {
  final String id;
  final String name;
  final String emoji;
  const SportType({required this.id, required this.name, required this.emoji});
}

const sportTypes = [
  SportType(id: 'billiards', name: 'Биллиард', emoji: '🎱'),
  SportType(id: 'darts', name: 'Дартс', emoji: '🎯'),
  SportType(id: 'basketball', name: 'Сагсан бөмбөг', emoji: '🏀'),
  SportType(id: 'volleyball', name: 'Волейбол', emoji: '🏐'),
];

/// Зөвхөн эдгээр спортод баг бүртгэнэ (серверийн TEAM_SPORT_KINDS)
const teamSportKinds = ['basketball', 'volleyball'];

SportType? sportById(String? id) {
  if (id == null) return null;
  for (final t in sportTypes) {
    if (t.id == id) return t;
  }
  return null;
}

class DueSummary {
  final String last;
  final String next;
  const DueSummary({required this.last, required this.next});
}

String money(num n) {
  if (n <= 0) return 'Дүн оруулаагүй';
  final digits = n.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return '$buf ₮';
}

String mnDate([DateTime? date]) {
  final d = date ?? DateTime.now();
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}.$m.$day';
}

String feeLabel(String status) {
  switch (status) {
    case 'paid':
      return 'Баталгаажсан';
    case 'pending':
      return 'Хянаж байна';
    case 'unpaid':
      return 'Төлөөгүй';
    case 'unset':
      return 'Дүн оруулаагүй';
    default:
      return 'Тодорхойгүй';
  }
}

String badgeClass(String status) {
  switch (status) {
    case 'demo-open':
    case 'upcoming':
    case 'pending':
      return 'amber';
    case 'open':
    case 'approved':
    case 'paid':
      return 'green';
    case 'interest':
      return 'blue';
    case 'rejected':
    case 'unpaid':
      return 'red';
    default:
      return 'gray';
  }
}

String statusName(String status) {
  switch (status) {
    case 'demo-open':
      return 'Демо бүртгэл';
    case 'open':
      return 'Бүртгэл нээлттэй';
    case 'interest':
      return 'Сонирхол авах';
    case 'upcoming':
      return 'Тун удахгүй';
    case 'closed':
      return 'Бүртгэл хаагдсан';
    case 'completed':
      return 'Дууссан';
    case 'pending':
      return 'Хүлээгдэж буй';
    case 'approved':
      return 'Батлагдсан';
    case 'rejected':
      return 'Татгалзсан';
    default:
      return status;
  }
}

String catName(String category) {
  switch (category) {
    case 'sport':
      return 'Спорт';
    case 'travel':
      return 'Олон улсын аялал';
    case 'training':
      return 'Сургалт';
    case 'expo':
      return 'Үзэсгэлэн';
    case 'other':
      return 'Бусад';
    default:
      return category;
  }
}

String? eventArtAsset(MraEvent event) {
  if (event.kind == 'sports') return 'assets/images/sports.webp';
  if (event.kind == 'nomination') return 'assets/images/honor.webp';
  if (event.kind == 'travel' && event.title.contains('BAUMA')) {
    return 'assets/images/bauma.webp';
  }
  if (event.kind == 'travel' && event.title.contains('Asphalt')) {
    return 'assets/images/asphalt.webp';
  }
  return null;
}

const eventFilters = [
  ('all', 'Бүгд'),
  ('sport', '🏆 Спорт'),
  ('travel', '✈️ Аялал'),
  ('training', '📚 Сургалт'),
  ('expo', '🛣️ Үзэсгэлэн'),
  ('other', 'Бусад'),
];
