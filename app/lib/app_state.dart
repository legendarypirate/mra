import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'seed.dart';
import 'theme.dart';

const dbKey = 'mra-connect-demo-v2';
const sessionKey = 'mra-hr-session-v9';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}

class AppState extends ChangeNotifier {
  late AppDb db;
  Session session = Session();
  String currentTab = 'home';
  String lastTab = 'events';
  String? activeEvent;
  int sportYear = 2026;
  String? sportKind;
  String sportZone = 'A';
  String sportStage = 'zones';
  int heroIndex = 0;
  String eventFilter = 'all';
  String eventSearch = '';
  String memberSearch = '';
  int memberYear = 2027;
  String? pendingEvent;
  String? pendingSport;

  SharedPreferences? _prefs;

  static Future<AppState> load() async {
    final state = AppState();
    await state._init();
    return state;
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs?.getString(dbKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map &&
            decoded['events'] is List &&
            decoded['companies'] is List) {
          db = AppDb.fromJson(Map<String, dynamic>.from(decoded));
        } else {
          db = makeSeed();
        }
      } catch (_) {
        db = makeSeed();
      }
    } else {
      db = makeSeed();
    }
    _migrate();
    final sessionRaw = _prefs?.getString(sessionKey);
    if (sessionRaw != null) {
      try {
        session = Session.fromJson(
          Map<String, dynamic>.from(jsonDecode(sessionRaw) as Map),
        );
      } catch (_) {
        session = Session();
      }
    }
    await save();
  }

  void _migrate() {
    if (db.sportInfo.isEmpty) db.sportInfo = seedSportInfo();
    db.sportMatches.putIfAbsent('billiards', () => []);
    db.sportMatches.putIfAbsent('darts', () => []);
    db.sportMatches.putIfAbsent('basketball', () => []);
    db.sportMatches.putIfAbsent('volleyball', () => []);
    db.version = 5;
  }

  Future<void> save() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString(dbKey, jsonEncode(db.toJson()));
    await prefs.setString(sessionKey, jsonEncode(session.toJson()));
  }

  void _touch() {
    save();
    notifyListeners();
  }

  MraEvent? eventById(String? id) {
    if (id == null) return null;
    for (final e in db.events) {
      if (e.id == id) return e;
    }
    return null;
  }

  Company? companyById(String? id) {
    if (id == null) return null;
    for (final c in db.companies) {
      if (c.id == id) return c;
    }
    return null;
  }

  Company? currentCompany() => companyById(session.companyId);

  List<Registration> myRegs() =>
      db.registrations.where((r) => r.companyId == session.companyId).toList();

  List<Registration> regsForEvent(String eventId) =>
      myRegs().where((r) => r.eventId == eventId).toList();

  DuesEntry fee(Company? company, int year) =>
      company?.dues['$year'] ?? DuesEntry();

  DueSummary dueSummary(Company? company) {
    final entries = company?.dues.entries.toList() ?? [];
    final paid = entries.where((e) => e.value.status == 'paid').toList()
      ..sort((a, b) => int.parse(b.key).compareTo(int.parse(a.key)));
    final next =
        entries
            .where(
              (e) => e.value.dueDate.isNotEmpty && e.value.status != 'paid',
            )
            .toList()
          ..sort((a, b) => a.value.dueDate.compareTo(b.value.dueDate));
    String lastText = 'Төлөлтийн мэдээлэл алга';
    if (paid.isNotEmpty) {
      final last = paid.first;
      var date = last.value.paidDate;
      if (date.isEmpty) {
        final match = RegExp(
          r'\d{4}\.\d{2}\.\d{2}',
        ).firstMatch(last.value.reference);
        date = match?.group(0) ?? 'Огноо оруулаагүй';
      }
      lastText = '${last.key} оны татвар · $date';
    }
    return DueSummary(
      last: lastText,
      next: next.isNotEmpty
          ? next.first.value.dueDate
          : 'Тов хараахан үүсээгүй',
    );
  }

  String sportState(String id) =>
      db.sportInfo[id]?.status ?? sportById(id)?.state ?? 'completed';

  SportInfo sportInfoFor(String id) =>
      db.sportInfo[id] ?? SportInfo(status: sportState(id));

  bool canRegister(MraEvent event) =>
      ['demo-open', 'open', 'interest'].contains(event.status);

  List<MraEvent> featuredEvents() {
    final open = db.events.where((e) => e.status != 'completed').toList();
    return open.take(4).toList();
  }

  List<MraEvent> filteredEvents() {
    final q = eventSearch.toLowerCase();
    return db.events.where((e) {
      final catOk = eventFilter == 'all' || e.category == eventFilter;
      final searchOk =
          q.isEmpty ||
          (e.title + e.subtitle + e.date).toLowerCase().contains(q);
      return catOk && searchOk;
    }).toList();
  }

  List<Company> filteredCompanies() {
    final q = memberSearch.toLowerCase();
    return db.companies
        .where((c) => c.name.toLowerCase().contains(q))
        .take(80)
        .toList();
  }

  List<Notice> visibleNotices() => db.notices
      .where((n) => n.audience == 'public' || session.role != 'guest')
      .toList();

  void showTab(String tab) {
    activeEvent = null;
    currentTab = tab;
    lastTab = tab;
    eventSearch = '';
    notifyListeners();
  }

  void showEvent(String id) {
    if (eventById(id) == null) return;
    lastTab = currentTab;
    activeEvent = id;
    if (id == 'ev-sports') {
      sportYear = 2026;
      sportKind = null;
      sportZone = 'A';
      sportStage = 'zones';
    }
    notifyListeners();
  }

  void backEvent() {
    if (activeEvent == 'ev-sports' && sportKind != null) {
      sportKind = null;
      notifyListeners();
      return;
    }
    activeEvent = null;
    currentTab = lastTab;
    notifyListeners();
  }

  void setHero(int index) {
    heroIndex = index;
    notifyListeners();
  }

  void setEventFilter(String filter) {
    eventFilter = filter;
    notifyListeners();
  }

  void setEventSearch(String value) {
    eventSearch = value;
    notifyListeners();
  }

  void setMemberSearch(String value) {
    memberSearch = value;
    notifyListeners();
  }

  void setMemberYear(int year) {
    memberYear = year;
    notifyListeners();
  }

  void setSportYear(int year) {
    sportYear = year;
    sportZone = 'A';
    sportStage = 'zones';
    notifyListeners();
  }

  void setSportKind(String? id) {
    sportKind = id;
    sportZone = 'A';
    sportStage = 'zones';
    notifyListeners();
  }

  void setSportZone(String zone) {
    sportZone = zone;
    notifyListeners();
  }

  void setSportStage(String stage) {
    sportStage = stage;
    notifyListeners();
  }

  String? login(String username, String password) {
    final user = username.trim().toLowerCase();
    Company? match;
    for (final c in db.companies) {
      if (c.username.toLowerCase() == user && c.password == password) {
        match = c;
        break;
      }
    }
    if (match == null) return 'HR нэвтрэх нэр эсвэл код буруу байна.';
    session = Session(role: 'hr', companyId: match.id);
    _touch();
    return null;
  }

  void logout() {
    session = Session();
    pendingEvent = null;
    pendingSport = null;
    _touch();
    showTab('profile');
  }

  /// Returns a user-facing block reason, or null if registration can open.
  String? registerBlockReason(String eventId, [String? selectedSport]) {
    if (eventId == 'ev-sports' &&
        (selectedSport == null ||
            !['basketball', 'volleyball'].contains(selectedSport) ||
            sportState(selectedSport) != 'open')) {
      return 'Энэ спортын бүртгэл нээлттэй биш байна.';
    }
    final event = eventById(eventId);
    if (event == null || !canRegister(event)) {
      return 'Энэ арга хэмжээний бүртгэл нээлттэй биш байна.';
    }
    if (session.isGuest) return 'guest';
    if (event.requiresDues) {
      final dues = fee(currentCompany(), 2026);
      if (dues.status != 'paid') {
        return 'dues';
      }
    }
    return null;
  }

  void submitRegistration({
    required String eventId,
    String? regId,
    String? sportKind,
    required String teamName,
    required String gender,
    required String captain,
    required String phone,
    required String note,
    required List<Player> players,
  }) {
    final event = eventById(eventId);
    final company = currentCompany();
    if (event == null || company == null || session.role != 'hr') return;
    Registration? existing;
    if (regId != null) {
      for (final r in db.registrations) {
        if (r.id == regId) existing = r;
      }
    }
    existing ??= Registration(
      id: 'reg${++db.nextId}',
      eventId: event.id,
      companyId: session.companyId!,
      companyName: company.name,
      createdAt: mnDate(),
    );
    if (!db.registrations.contains(existing)) {
      db.registrations.insert(0, existing);
    }
    existing
      ..teamName = teamName.trim()
      ..gender = gender
      ..captain = captain.trim()
      ..phone = phone.trim()
      ..note = note
      ..players = players
      ..status = 'pending';
    if (event.id == 'ev-sports') {
      existing.sportKind = existing.sportKind ?? sportKind;
      existing.sportYear = 2026;
    }
    _touch();
  }

  void cancelRegistration(String id) {
    db.registrations.removeWhere(
      (r) => r.id == id && r.companyId == session.companyId,
    );
    _touch();
  }

  void submitReceipt({required String reference, required String paidDate}) {
    final company = currentCompany();
    if (company == null) return;
    final current = fee(company, memberYear);
    company.dues['$memberYear'] = DuesEntry(
      amount: current.amount,
      status: 'pending',
      reference: reference,
      paidDate: paidDate,
      dueDate: current.dueDate,
    );
    _touch();
  }

  Future<void> shareEvent(MraEvent event) async {
    final text =
        'MRA Connect — ${event.title}\n${event.date}\n${event.venue}\n${event.summary}';
    await Clipboard.setData(ClipboardData(text: text));
  }

  Future<bool> openUrl(String url) async {
    if (!url.toLowerCase().startsWith('https://')) return false;
    final uri = Uri.parse(url);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
      backgroundColor: const Color(0xFF153352),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(milliseconds: 3400),
    ),
  );
}

InputDecoration mraInput(String? hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF8E9AAB), fontSize: 12),
    filled: true,
    fillColor: const Color(0xFFFBFCFE),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: Color(0xFFE0E7F0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: Color(0xFFE0E7F0)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: Color(0xFF6593CA)),
    ),
  );
}

class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool wide;
  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.wide = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: wide ? double.infinity : null,
      height: 46,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon ?? Icons.arrow_forward,
          size: 17,
          color: MraColors.navy,
        ),
        label: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF172844),
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: MraColors.gold,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
