class Player {
  String name;
  String sub;
  Player({this.name = '', this.sub = ''});

  Map<String, dynamic> toJson() => {'name': name, 'sub': sub};

  factory Player.fromJson(Map<String, dynamic>? json) =>
      Player(name: '${json?['name'] ?? ''}', sub: '${json?['sub'] ?? ''}');

  Player copy() => Player(name: name, sub: sub);
}

class DuesEntry {
  num amount;
  String status;
  String reference;
  String paidDate;
  String dueDate;

  DuesEntry({
    this.amount = 0,
    this.status = 'unset',
    this.reference = '',
    this.paidDate = '',
    this.dueDate = '',
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'status': status,
    'reference': reference,
    'paidDate': paidDate,
    'dueDate': dueDate,
  };

  factory DuesEntry.fromJson(Map<String, dynamic>? json) => DuesEntry(
    amount: json?['amount'] is num ? json!['amount'] as num : 0,
    status: '${json?['status'] ?? 'unset'}',
    reference: '${json?['reference'] ?? ''}',
    paidDate: '${json?['paidDate'] ?? ''}',
    dueDate: '${json?['dueDate'] ?? ''}',
  );
}

class Company {
  String id;
  String name;
  String username;
  String password;
  String contact;
  String email;
  Map<String, DuesEntry> dues;

  Company({
    required this.id,
    required this.name,
    required this.username,
    required this.password,
    this.contact = '',
    this.email = '',
    Map<String, DuesEntry>? dues,
  }) : dues = dues ?? {};

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'password': password,
    'contact': contact,
    'email': email,
    'dues': dues.map((k, v) => MapEntry(k, v.toJson())),
  };

  factory Company.fromJson(Map<String, dynamic> json) {
    final rawDues = json['dues'];
    final dues = <String, DuesEntry>{};
    if (rawDues is Map) {
      for (final entry in rawDues.entries) {
        dues['${entry.key}'] = DuesEntry.fromJson(
          entry.value is Map<String, dynamic>
              ? entry.value as Map<String, dynamic>
              : Map<String, dynamic>.from(entry.value as Map),
        );
      }
    }
    return Company(
      id: '${json['id']}',
      name: '${json['name']}',
      username: '${json['username']}',
      password: '${json['password']}',
      contact: '${json['contact'] ?? ''}',
      email: '${json['email'] ?? ''}',
      dues: dues,
    );
  }
}

class MraEvent {
  String id;
  String title;
  String subtitle;
  String category;
  String kind;
  String theme;
  String emoji;
  String date;
  String venue;
  String status;
  String summary;
  String details;
  String requirements;
  String source;
  bool demo;
  bool requiresDues;

  MraEvent({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.kind,
    required this.theme,
    required this.emoji,
    required this.date,
    required this.venue,
    required this.status,
    required this.summary,
    required this.details,
    required this.requirements,
    this.source = '',
    this.demo = false,
    this.requiresDues = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'category': category,
    'kind': kind,
    'theme': theme,
    'emoji': emoji,
    'date': date,
    'venue': venue,
    'status': status,
    'summary': summary,
    'details': details,
    'requirements': requirements,
    'source': source,
    'demo': demo,
    'requiresDues': requiresDues,
  };

  factory MraEvent.fromJson(Map<String, dynamic> json) => MraEvent(
    id: '${json['id']}',
    title: '${json['title']}',
    subtitle: '${json['subtitle']}',
    category: '${json['category']}',
    kind: '${json['kind']}',
    theme: '${json['theme']}',
    emoji: '${json['emoji']}',
    date: '${json['date']}',
    venue: '${json['venue']}',
    status: '${json['status']}',
    summary: '${json['summary'] ?? ''}',
    details: '${json['details'] ?? ''}',
    requirements: '${json['requirements'] ?? ''}',
    source: '${json['source'] ?? ''}',
    demo: json['demo'] == true,
    requiresDues: json['requiresDues'] == true,
  );
}

class Notice {
  String id;
  String title;
  String body;
  String date;
  String audience;
  bool official;
  bool demo;

  Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.audience = 'public',
    this.official = false,
    this.demo = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'date': date,
    'audience': audience,
    'official': official,
    'demo': demo,
  };

  factory Notice.fromJson(Map<String, dynamic> json) => Notice(
    id: '${json['id']}',
    title: '${json['title']}',
    body: '${json['body']}',
    date: '${json['date']}',
    audience: '${json['audience'] ?? 'public'}',
    official: json['official'] == true,
    demo: json['demo'] == true,
  );
}

class Registration {
  String id;
  String eventId;
  String companyId;
  String companyName;
  String createdAt;
  String status;
  String teamName;
  String gender;
  String captain;
  String phone;
  String note;
  List<Player> players;
  String? sportKind;
  int? sportYear;

  Registration({
    required this.id,
    required this.eventId,
    required this.companyId,
    required this.companyName,
    required this.createdAt,
    this.status = 'pending',
    this.teamName = '',
    this.gender = '',
    this.captain = '',
    this.phone = '',
    this.note = '',
    List<Player>? players,
    this.sportKind,
    this.sportYear,
  }) : players = players ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'eventId': eventId,
    'companyId': companyId,
    'companyName': companyName,
    'createdAt': createdAt,
    'status': status,
    'teamName': teamName,
    'gender': gender,
    'captain': captain,
    'phone': phone,
    'note': note,
    'players': players.map((p) => p.toJson()).toList(),
    if (sportKind != null) 'sportKind': sportKind,
    if (sportYear != null) 'sportYear': sportYear,
  };

  factory Registration.fromJson(Map<String, dynamic> json) => Registration(
    id: '${json['id']}',
    eventId: '${json['eventId']}',
    companyId: '${json['companyId']}',
    companyName: '${json['companyName'] ?? ''}',
    createdAt: '${json['createdAt'] ?? ''}',
    status: '${json['status'] ?? 'pending'}',
    teamName: '${json['teamName'] ?? ''}',
    gender: '${json['gender'] ?? ''}',
    captain: '${json['captain'] ?? ''}',
    phone: '${json['phone'] ?? ''}',
    note: '${json['note'] ?? ''}',
    players: [
      for (final p in (json['players'] as List? ?? const []))
        Player.fromJson(
          p is Map<String, dynamic> ? p : Map<String, dynamic>.from(p as Map),
        ),
    ],
    sportKind: json['sportKind']?.toString(),
    sportYear: json['sportYear'] is int
        ? json['sportYear'] as int
        : int.tryParse('${json['sportYear'] ?? ''}'),
  );
}

class SportMatch {
  String id;
  String stage;
  String zone;
  String teamA;
  String teamB;
  num scoreA;
  num scoreB;
  String when;

  SportMatch({
    required this.id,
    this.stage = 'zones',
    this.zone = 'A',
    this.teamA = '',
    this.teamB = '',
    this.scoreA = 0,
    this.scoreB = 0,
    this.when = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'stage': stage,
    'zone': zone,
    'teamA': teamA,
    'teamB': teamB,
    'scoreA': scoreA,
    'scoreB': scoreB,
    'when': when,
  };

  factory SportMatch.fromJson(Map<String, dynamic> json) => SportMatch(
    id: '${json['id']}',
    stage: '${json['stage'] ?? 'zones'}',
    zone: '${json['zone'] ?? 'A'}',
    teamA: '${json['teamA'] ?? ''}',
    teamB: '${json['teamB'] ?? ''}',
    scoreA: json['scoreA'] is num ? json['scoreA'] as num : 0,
    scoreB: json['scoreB'] is num ? json['scoreB'] as num : 0,
    when: '${json['when'] ?? ''}',
  );
}

class SportInfo {
  String status;
  String date;
  String venue;
  SportInfo({
    this.status = 'completed',
    this.date = 'Огноо зарлагдана',
    this.venue = 'Байршил зарлагдана',
  });

  Map<String, dynamic> toJson() => {
    'status': status,
    'date': date,
    'venue': venue,
  };

  factory SportInfo.fromJson(Map<String, dynamic>? json) => SportInfo(
    status: '${json?['status'] ?? 'completed'}',
    date: '${json?['date'] ?? 'Огноо зарлагдана'}',
    venue: '${json?['venue'] ?? 'Байршил зарлагдана'}',
  );
}

class SportType {
  final String id;
  final String name;
  final String emoji;
  final String state;
  final String hint;
  const SportType({
    required this.id,
    required this.name,
    required this.emoji,
    required this.state,
    required this.hint,
  });
}

const sportTypes = [
  SportType(
    id: 'billiards',
    name: 'Биллиард',
    emoji: '🎱',
    state: 'completed',
    hint: '2026 оны тэмцээн дууссан',
  ),
  SportType(
    id: 'darts',
    name: 'Дартс',
    emoji: '🎯',
    state: 'completed',
    hint: '2026 оны тэмцээн дууссан',
  ),
  SportType(
    id: 'basketball',
    name: 'Сагсан бөмбөг',
    emoji: '🏀',
    state: 'open',
    hint: 'Багийн бүртгэл · Демо',
  ),
  SportType(
    id: 'volleyball',
    name: 'Волейбол',
    emoji: '🏐',
    state: 'open',
    hint: 'Багийн бүртгэл · Демо',
  ),
];

SportType? sportById(String? id) {
  if (id == null) return null;
  for (final t in sportTypes) {
    if (t.id == id) return t;
  }
  return null;
}

class Session {
  String role;
  String? companyId;
  Session({this.role = 'guest', this.companyId});

  bool get isHr => role == 'hr';
  bool get isGuest => role != 'hr';

  Map<String, dynamic> toJson() => {'role': role, 'companyId': companyId};

  factory Session.fromJson(Map<String, dynamic>? json) {
    final role = '${json?['role'] ?? 'guest'}';
    if (role != 'hr' && role != 'guest') {
      return Session();
    }
    return Session(role: role, companyId: json?['companyId']?.toString());
  }
}

class AppDb {
  int version;
  int nextId;
  List<MraEvent> events;
  List<Company> companies;
  List<Registration> registrations;
  List<Notice> notices;
  Map<String, SportInfo> sportInfo;
  Map<String, List<SportMatch>> sportMatches;

  AppDb({
    this.version = 5,
    this.nextId = 100,
    required this.events,
    required this.companies,
    required this.registrations,
    required this.notices,
    required this.sportInfo,
    required this.sportMatches,
  });

  Map<String, dynamic> toJson() => {
    'version': version,
    'nextId': nextId,
    'events': events.map((e) => e.toJson()).toList(),
    'companies': companies.map((c) => c.toJson()).toList(),
    'registrations': registrations.map((r) => r.toJson()).toList(),
    'notices': notices.map((n) => n.toJson()).toList(),
    'sportInfo': sportInfo.map((k, v) => MapEntry(k, v.toJson())),
    'sportMatches': sportMatches.map(
      (k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()),
    ),
  };

  factory AppDb.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> asMap(dynamic value) => value is Map<String, dynamic>
        ? value
        : Map<String, dynamic>.from(value as Map);

    final sportInfo = <String, SportInfo>{};
    final rawInfo = json['sportInfo'];
    if (rawInfo is Map) {
      for (final entry in rawInfo.entries) {
        sportInfo['${entry.key}'] = SportInfo.fromJson(asMap(entry.value));
      }
    }

    final sportMatches = <String, List<SportMatch>>{
      'billiards': [],
      'darts': [],
      'basketball': [],
      'volleyball': [],
    };
    final rawMatches = json['sportMatches'];
    if (rawMatches is Map) {
      for (final entry in rawMatches.entries) {
        final list = entry.value is List ? entry.value as List : const [];
        sportMatches['${entry.key}'] = [
          for (final m in list) SportMatch.fromJson(asMap(m)),
        ];
      }
    }

    return AppDb(
      version: json['version'] is int ? json['version'] as int : 5,
      nextId: json['nextId'] is int ? json['nextId'] as int : 100,
      events: [
        for (final e in (json['events'] as List? ?? const []))
          MraEvent.fromJson(asMap(e)),
      ],
      companies: [
        for (final c in (json['companies'] as List? ?? const []))
          Company.fromJson(asMap(c)),
      ],
      registrations: [
        for (final r in (json['registrations'] as List? ?? const []))
          Registration.fromJson(asMap(r)),
      ],
      notices: [
        for (final n in (json['notices'] as List? ?? const []))
          Notice.fromJson(asMap(n)),
      ],
      sportInfo: sportInfo,
      sportMatches: sportMatches,
    );
  }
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
