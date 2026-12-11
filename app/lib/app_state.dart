import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'models.dart';
import 'theme.dart';

/// Context-гүй газраас (жишээ нь 401 үед) мэдэгдэл харуулахад
final messengerKey = GlobalKey<ScaffoldMessengerState>();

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

class Session {
  final bool isHr;
  const Session(this.isHr);
  bool get isGuest => !isHr;
}

/// Нэг өгөгдлийн (events, notices, ...) ачааллын төлөв
class LoadState {
  bool loading = false;
  bool loaded = false;
  String? error;
}

class AppState extends ChangeNotifier {
  final ApiClient api;

  // ---- Серверээс ----
  List<MraEvent> events = [];
  List<Notice> notices = [];
  List<Company> companies = [];
  Company? company;
  List<DuesEntry> dues = [];
  List<Registration> registrations = [];

  /// '$kind-$year' → тухайн оны мэдээлэл, тоглолтууд
  final Map<String, SportSeason> sportSeasons = {};

  /// Серверийн SEASON_YEAR (/me эсвэл /sports хариунаас шинэчлэгдэнэ)
  int seasonYear = 2026;

  final Map<String, LoadState> _loads = {};

  // ---- Дэлгэцийн төлөв ----
  String currentTab = 'home';
  String lastTab = 'events';
  int? activeEvent;
  int sportYear = 2026;
  String? sportKind;
  int heroIndex = 0;
  String eventFilter = 'all';
  String eventSearch = '';
  String memberSearch = '';
  int memberYear = 2027;
  int? pendingEvent;
  String? pendingSport;

  AppState({ApiClient? api}) : api = api ?? ApiClient() {
    this.api.onUnauthorized = _onUnauthorized;
  }

  static Future<AppState> load({ApiClient? api}) async {
    final state = AppState(api: api);
    await state.api.loadToken();
    state.refreshAll();
    return state;
  }

  Session get session => Session(api.hasToken);

  LoadState loadState(String key) => _loads.putIfAbsent(key, LoadState.new);

  Future<void> _run(String key, Future<void> Function() body) async {
    final s = loadState(key);
    s.loading = true;
    s.error = null;
    notifyListeners();
    try {
      await body();
      s.loaded = true;
    } on ApiException catch (e) {
      s.error = e.message;
    } catch (e) {
      s.error = 'Алдаа гарлаа: $e';
    } finally {
      s.loading = false;
      notifyListeners();
    }
  }

  void _onUnauthorized() {
    _clearHr();
    loadNotices();
    notifyListeners();
    messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        toastBar('Нэвтрэх хугацаа дууссан. HR эрхээр дахин нэвтэрнэ үү.'),
      );
  }

  void _clearHr() {
    company = null;
    dues = [];
    registrations = [];
    pendingEvent = null;
    pendingSport = null;
    _loads.remove('me');
    _loads.remove('regs');
  }

  // ---- Ачаалах ----

  Future<void> refreshAll() => Future.wait([
    loadEvents(),
    loadNotices(),
    if (session.isHr) ...[loadMe(), loadRegistrations()],
  ]);

  Future<void> loadEvents() => _run('events', () async {
    final data = await api.get('/events');
    events = [for (final e in asList(data['items'])) MraEvent.fromJson(e)];
  });

  /// Нэг арга хэмжээг шинэчилнэ (дэлгэрэнгүй дэлгэц)
  Future<void> loadEvent(int id) => _run('event:$id', () async {
    final event = MraEvent.fromJson(asMap(await api.get('/events/$id')));
    final i = events.indexWhere((e) => e.id == id);
    if (i >= 0) {
      events[i] = event;
    } else {
      events.add(event);
    }
  });

  Future<void> loadNotices() => _run('notices', () async {
    final data = await api.get('/notices');
    notices = [for (final n in asList(data['items'])) Notice.fromJson(n)];
  });

  Future<void> loadCompanies() => _run('companies', () async {
    final data = await api.get('/companies');
    companies = [for (final c in asList(data['items'])) Company.fromJson(c)];
  });

  Future<void> loadMe() async {
    if (!session.isHr) return;
    await _run('me', () async {
      final data = asMap(await api.get('/me'));
      company = Company.fromJson(asMap(data['company']));
      dues = [for (final d in asList(data['dues'])) DuesEntry.fromJson(d)];
      _setSeason(data['seasonYear']);
    });
  }

  Future<void> loadRegistrations() async {
    if (!session.isHr) return;
    await _run('regs', () async {
      final data = await api.get('/registrations');
      registrations = [
        for (final r in asList(data['items'])) Registration.fromJson(r),
      ];
    });
  }

  /// 4 спортын тухайн оны мэдээлэл, тоглолт
  Future<void> loadSports(int year) => _run('sports:$year', () async {
    final results = await Future.wait([
      for (final t in sportTypes)
        api.get('/sports/${t.id}', query: {'year': '$year'}),
    ]);
    for (var i = 0; i < sportTypes.length; i++) {
      final data = asMap(results[i]);
      sportSeasons['${sportTypes[i].id}-$year'] = SportSeason.fromJson(data);
      _setSeason(data['seasonYear']);
    }
  });

  void _setSeason(dynamic value) {
    if (value is! int || value == seasonYear) return;
    final follow = sportYear == seasonYear;
    final followMember = memberYear == seasonYear + 1;
    seasonYear = value;
    if (follow) sportYear = value;
    if (followMember) memberYear = value + 1;
  }

  // ---- Уншигч ----

  MraEvent? eventById(int? id) {
    if (id == null) return null;
    for (final e in events) {
      if (e.id == id) return e;
    }
    return null;
  }

  MraEvent? get sportsEvent {
    for (final e in events) {
      if (e.isSports) return e;
    }
    return null;
  }

  Company? currentCompany() => company;

  List<Registration> myRegs() => registrations;

  List<Registration> regsForEvent(int eventId) =>
      registrations.where((r) => r.eventId == eventId).toList();

  /// Энэ улиралд тухайн спортод илгээсэн багууд
  List<Registration> regsForSport(String kind) => registrations
      .where(
        (r) =>
            r.eventKind == 'sports' &&
            r.sportKind == kind &&
            (r.sportYear ?? seasonYear) == seasonYear,
      )
      .toList();

  DuesEntry fee(int year) {
    for (final d in dues) {
      if (d.year == year) return d;
    }
    return DuesEntry(year: year);
  }

  DueSummary dueSummary() {
    final paid = dues.where((d) => d.status == 'paid').toList()
      ..sort((a, b) => b.year.compareTo(a.year));
    final next =
        dues.where((d) => d.dueDate.isNotEmpty && d.status != 'paid').toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    // Төлсөн бол дараагийн хугацааг сервер paidDate + 1 жилээр тооцдог
    final nextFromPaid = paid.isNotEmpty ? paid.first.dueDate : '';
    String lastText = 'Төлөлтийн мэдээлэл алга';
    if (paid.isNotEmpty) {
      final last = paid.first;
      final date = last.paidDate.isEmpty ? 'Огноо оруулаагүй' : last.paidDate;
      lastText = '${last.year} оны татвар · $date';
    }
    return DueSummary(
      last: lastText,
      next: next.isNotEmpty
          ? next.first.dueDate
          : (nextFromPaid.isNotEmpty ? nextFromPaid : 'Тов хараахан үүсээгүй'),
    );
  }

  SportSeason? sportSeason(String kind, int year) =>
      sportSeasons['$kind-$year'];

  String sportState(String kind) =>
      sportSeason(kind, seasonYear)?.info.status ?? 'completed';

  SportInfo sportInfoFor(String kind) =>
      sportSeason(kind, seasonYear)?.info ?? const SportInfo();

  bool canRegister(MraEvent event) =>
      ['demo-open', 'open', 'interest'].contains(event.status);

  List<MraEvent> featuredEvents() =>
      events.where((e) => e.status != 'completed').take(4).toList();

  List<MraEvent> filteredEvents() {
    final q = eventSearch.toLowerCase();
    return events.where((e) {
      final catOk = eventFilter == 'all' || e.category == eventFilter;
      final searchOk =
          q.isEmpty ||
          (e.title + e.subtitle + e.date).toLowerCase().contains(q);
      return catOk && searchOk;
    }).toList();
  }

  List<Company> filteredCompanies() {
    final q = memberSearch.toLowerCase();
    return companies
        .where((c) => c.name.toLowerCase().contains(q))
        .take(80)
        .toList();
  }

  /// Сервер зочинд зөвхөн нийтийн мэдэгдэл буцаадаг
  List<Notice> visibleNotices() => notices;

  // ---- Навигаци ----

  void showTab(String tab) {
    activeEvent = null;
    currentTab = tab;
    lastTab = tab;
    eventSearch = '';
    notifyListeners();
    if (tab == 'members' && !loadState('companies').loaded) loadCompanies();
  }

  void showEvent(int id) {
    final event = eventById(id);
    if (event == null) return;
    lastTab = currentTab;
    activeEvent = id;
    if (event.isSports) {
      sportYear = seasonYear;
      sportKind = null;
      loadSports(seasonYear);
    } else {
      loadEvent(id);
    }
    notifyListeners();
  }

  void backEvent() {
    final event = eventById(activeEvent);
    if (event != null && event.isSports && sportKind != null) {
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
    notifyListeners();
    if (!loadState('sports:$year').loaded) loadSports(year);
  }

  void setSportKind(String? id) {
    sportKind = id;
    notifyListeners();
  }

  // ---- Үйлдэл: алдааны мессеж буцаана, амжилттай бол null ----

  Future<String?> _act(Future<void> Function() body) async {
    try {
      await body();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> login(String username, String password) => _act(() async {
    final data = asMap(
      await api.post('/auth/login', {
        'username': username.trim(),
        'password': password,
      }),
    );
    await api.setToken('${data['token']}');
    company = Company.fromJson(asMap(data['company']));
    notifyListeners();
    await Future.wait([loadMe(), loadRegistrations(), loadNotices()]);
  });

  Future<void> logout() async {
    await api.setToken(null);
    _clearHr();
    showTab('profile');
    await loadNotices();
  }

  /// Арга хэмжээ, спорт нээлттэй эсэх. 'guest', 'dues' эсвэл шалтгаан; null бол болно.
  /// Сервер ч мөн адил шалгана.
  String? registerBlockReason(int? eventId, [String? selectedSport]) {
    final event = eventById(eventId);
    if (event != null &&
        event.isSports &&
        (selectedSport == null ||
            !teamSportKinds.contains(selectedSport) ||
            sportState(selectedSport) != 'open')) {
      return 'Энэ спортын бүртгэл нээлттэй биш байна.';
    }
    if (event == null || !canRegister(event)) {
      return 'Энэ арга хэмжээний бүртгэл нээлттэй биш байна.';
    }
    if (session.isGuest) return 'guest';
    if (event.requiresDues && fee(seasonYear).status != 'paid') return 'dues';
    return null;
  }

  Future<String?> saveRegistration({
    required int eventId,
    Registration? existing,
    String? sportKind,
    required String teamName,
    required String gender,
    required String captain,
    required String phone,
    required String note,
    required List<Player> players,
  }) => _act(() async {
    final body = {
      'teamName': teamName.trim(),
      'gender': gender,
      'captain': captain.trim(),
      'phone': phone.trim(),
      'note': note,
      'players': [for (final p in players) p.toJson()],
    };
    if (existing != null) {
      await api.put('/registrations/${existing.id}', body);
    } else {
      await api.post('/registrations', {
        'eventId': eventId,
        'sportKind': ?sportKind,
        ...body,
      });
    }
    await loadRegistrations();
  });

  Future<String?> cancelRegistration(int id) => _act(() async {
    await api.delete('/registrations/$id');
    await loadRegistrations();
  });

  Future<String?> submitReceipt({
    required int year,
    required String reference,
    required String paidDate,
  }) => _act(() async {
    await api.post('/dues/$year/receipt', {
      'reference': reference.trim(),
      'paidDate': paidDate,
    });
    await loadMe();
  });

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

SnackBar toastBar(String message) => SnackBar(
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
);

void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(toastBar(message));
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

  /// Хүсэлт явж байхад: дарах боломжгүй, эргэлддэг дүрс
  final bool busy;
  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.wide = true,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: wide ? double.infinity : null,
      height: 46,
      child: FilledButton.icon(
        onPressed: busy ? null : onPressed,
        icon: busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: MraColors.navy,
                ),
              )
            : Icon(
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
          disabledBackgroundColor: MraColors.gold.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
