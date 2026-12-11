import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/ui.dart';
import 'dialogs.dart';

class SportScreen extends StatelessWidget {
  const SportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final type = sportById(state.sportKind);
    return RefreshList(
      padding: EdgeInsets.zero,
      onRefresh: () => Future.wait([
        state.loadSports(state.sportYear),
        state.loadRegistrations(),
      ]),
      children: [
        const _SportCover(),
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 17, 17, 30),
          child: type == null ? const _Overview() : _SportDetail(type: type),
        ),
      ],
    );
  }
}

class _SportCover extends StatelessWidget {
  const _SportCover();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 260),
      padding: const EdgeInsets.fromLTRB(21, 15, 21, 27),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B223F), Color(0xFF153E66), Color(0xFF375E7A)],
          stops: [0.05, 0.67, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: 70,
            child: Transform.rotate(
              angle: -0.2,
              child: Text(
                '🏆',
                style: TextStyle(
                  fontSize: 105,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoverBack(onTap: state.backEvent),
              const SizedBox(height: 19),
              Text(
                'MRA SPORTS • ${state.sportYear}',
                style: const TextStyle(
                  color: Color(0xFFF7C66C),
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 9),
              const Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.9,
                  ),
                  children: [
                    TextSpan(text: 'Авто замчдын\n'),
                    TextSpan(
                      text: 'спортын арга хэмжээ',
                      style: TextStyle(color: Color(0xFFFFD36C)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Нэг талбар. Дөрвөн спорт. Бүх баг, бүртгэл, үр дүн.',
                style: TextStyle(
                  color: Color(0xFFD0DFEC),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: const [
                  _Tag('🎱 Биллиард'),
                  _Tag('🎯 Дартс'),
                  _Tag('🏀 Сагс'),
                  _Tag('🏐 Волейбол'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoverBack extends StatelessWidget {
  final VoidCallback onTap;
  const _CoverBack({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.31)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Icon(Icons.chevron_left, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFFE1E9F2), fontSize: 9),
      ),
    );
  }
}

class _YearSwitch extends StatelessWidget {
  const _YearSwitch();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _YearBtn(
            year: state.seasonYear,
            caption: 'Бүртгэл, мэдээ',
            selected: state.sportYear == state.seasonYear,
            onTap: () => state.setSportYear(state.seasonYear),
          ),
          _YearBtn(
            year: state.seasonYear - 1,
            caption: 'Архив',
            selected: state.sportYear == state.seasonYear - 1,
            onTap: () => state.setSportYear(state.seasonYear - 1),
          ),
        ],
      ),
    );
  }
}

class _YearBtn extends StatelessWidget {
  final int year;
  final String caption;
  final bool selected;
  final VoidCallback onTap;
  const _YearBtn({
    required this.year,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF102C4D).withValues(alpha: 0.09),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Text(
                '$year',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: selected
                      ? const Color(0xFF163452)
                      : const Color(0xFF7A889C),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                caption,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? const Color(0xFF163452)
                      : const Color(0xFF7A889C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final year2026 = state.sportYear == state.seasonYear;
    final load = state.loadState('sports:${state.sportYear}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _YearSwitch(),
        if (load.error != null)
          ErrorBlock(
            message: load.error!,
            onRetry: () => state.loadSports(state.sportYear),
            compact: true,
          )
        else if (load.loading && !load.loaded)
          const LinearProgressIndicator(
            minHeight: 2,
            color: Color(0xFFF8BC50),
            backgroundColor: Color(0xFFE9EDF4),
          ),
        Text(
          year2026 ? 'ЭНЭ ЖИЛИЙН ХӨТӨЛБӨР' : '${state.sportYear} ОНЫ АРХИВ',
          style: const TextStyle(
            fontSize: 9,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w900,
            color: Color(0xFFB1802D),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          year2026 ? '4 спортын төрөл' : '${state.sportYear} оны спортын архив',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          year2026
              ? 'Биллиард, дартс дууссан. Сагс болон волейболын багийн бүртгэл нээлттэй.'
              : '${state.sportYear} оны тоглолт, зооны оноо, bracket-ийн албан мэдээлэл нийтлэгдсэн бол төрлөө сонгоод үзнэ үү.',
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF7A8A9C),
            height: 1.65,
          ),
        ),
        const SizedBox(height: 17),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.92,
          children: [for (final t in sportTypes) _KindCard(type: t)],
        ),
        if (year2026) const _RegisterTiles(),
      ],
    );
  }
}

class _KindCard extends StatelessWidget {
  final SportType type;
  const _KindCard({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final year2025 = state.sportYear != state.seasonYear;
    final open = state.sportState(type.id) == 'open';
    final archived =
        state.sportSeason(type.id, state.sportYear)?.matches.length ?? 0;
    final glow = switch (type.id) {
      'basketball' => const Color(0xFFFFF2E3),
      'volleyball' => const Color(0xFFECF5FF),
      'darts' => const Color(0xFFF2EBFA),
      _ => const Color(0xFFEAF8F1),
    };
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFFE4EAF2)),
      ),
      child: InkWell(
        onTap: () => state.setSportKind(type.id),
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            Positioned(
              top: -24,
              right: -25,
              child: Container(
                width: 75,
                height: 75,
                decoration: BoxDecoration(color: glow, shape: BoxShape.circle),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.emoji, style: const TextStyle(fontSize: 41)),
                  const SizedBox(height: 12),
                  Text(
                    type.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    year2025
                        ? (archived > 0
                              ? '$archived тоглолт'
                              : 'Архивын үр дүн хүлээгдэж байна')
                        : (open
                              ? 'Багийн бүртгэл нээлттэй'
                              : '${state.seasonYear} оны тэмцээн дууссан'),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF8C99A8),
                      height: 1.45,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: StatusPill(
                          label: year2025
                              ? '${state.sportYear} он'
                              : (open ? 'Бүртгэл нээлттэй' : 'Дууссан'),
                          badge: year2025 ? 'blue' : (open ? 'green' : 'gray'),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: Color(0xFF607999),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterTiles extends StatelessWidget {
  const _RegisterTiles();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final open = sportTypes.where((t) => state.sportState(t.id) == 'open');
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.seasonYear} · БАГИЙН БҮРТГЭЛ',
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFB1802D),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Бүртгүүлэх спорт',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                '● Бүртгэл нээлттэй',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF12845C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final t in open)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFE6EAF2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 43,
                      height: 43,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.id == 'basketball'
                            ? const Color(0xFFFFF2E3)
                            : const Color(0xFFECF5FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        t.emoji,
                        style: const TextStyle(fontSize: 27),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final mine = state.session.isHr
                              ? state.regsForSport(t.id)
                              : const <Registration>[];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                mine.isEmpty
                                    ? 'Компанийн HR баг бүртгүүлнэ'
                                    : '${mine.length} баг илгээсэн · ${mine.map((r) => statusName(r.status)).join(', ')}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF8392A5),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    FilledButton(
                      onPressed: () => registerSport(context, t.id),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF8BC50),
                        foregroundColor: const Color(0xFF132946),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 9,
                        ),
                        minimumSize: Size.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        state.session.isGuest ? 'Нэвтрэх' : 'Бүртгүүлэх',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> registerSport(BuildContext context, String sportId) async {
  final state = AppScope.of(context);
  if (!teamSportKinds.contains(sportId) ||
      state.sportState(sportId) != 'open') {
    showToast(context, 'Энэ спортын тэмцээн дууссан.');
    return;
  }
  final eventId = state.sportsEvent?.id;
  if (eventId == null) return;
  final reason = state.registerBlockReason(eventId, sportId);
  if (reason == 'guest') {
    state.pendingEvent = eventId;
    state.pendingSport = sportId;
    showToast(context, 'Бүртгүүлэхийн тулд HR эрхээр нэвтэрнэ үү.');
    await showLoginDialog(context);
    return;
  }
  if (reason == 'dues') {
    showToast(
      context,
      'Энэ арга хэмжээнд ${state.seasonYear} оны татвар баталгаажсан байх ёстой.',
    );
    state.showTab('members');
    return;
  }
  if (reason != null) {
    showToast(context, reason);
    return;
  }
  await showRegisterDialog(context, eventId: eventId, sportKind: sportId);
}

class _SportDetail extends StatelessWidget {
  final SportType type;
  const _SportDetail({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _YearSwitch(),
        GestureDetector(
          onTap: () => state.setSportKind(null),
          child: const Row(
            children: [
              Icon(Icons.chevron_left, size: 15, color: Color(0xFF55708F)),
              SizedBox(width: 4),
              Text(
                'Бүх төрлийг харах',
                style: TextStyle(
                  color: Color(0xFF55708F),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              width: 63,
              height: 63,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFE6ECF3)),
              ),
              child: Text(type.emoji, style: const TextStyle(fontSize: 40)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${state.sportYear} ОНЫ ${state.sportYear != state.seasonYear ? 'АРХИВ' : 'АРГА ХЭМЖЭЭ'}',
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFB1802D),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    type.name,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (state.sportYear != state.seasonYear)
          _History(type: type)
        else
          _Year2026(type: type),
      ],
    );
  }
}

class _Year2026 extends StatelessWidget {
  final SportType type;
  const _Year2026({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final info = state.sportInfoFor(type.id);
    final completed = state.sportState(type.id) == 'completed';
    final mine = state.session.isHr
        ? state.regsForSport(type.id)
        : <Registration>[];
    final matches =
        state.sportSeason(type.id, state.seasonYear)?.matches ?? const [];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF163554), Color(0xFF34759C)],
            ),
          ),
          child: Row(
            children: [
              Text(type.emoji, style: const TextStyle(fontSize: 52)),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'МАЗХ · ${state.seasonYear}',
                      style: TextStyle(
                        color: Color(0xFFD1E7F4),
                        letterSpacing: 0.8,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      type.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StatusPill(
                      label: completed ? 'Дууссан' : 'Бүртгэл нээлттэй',
                      badge: completed ? 'gray' : 'green',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE7EDF4)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: completed
                      ? const Color(0xFF7890A8)
                      : const Color(0xFF0F936E),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  completed ? '✓' : '↗',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      completed
                          ? '${state.seasonYear} оны тэмцээн дууссан'
                          : 'Баг бүртгүүлэх боломжтой',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      completed
                          ? (matches.isEmpty
                                ? 'Албан ёсны ${state.seasonYear} оны багийн оноо, тэмцээний үр дүн оруулаагүй. Доорх товчоор ${state.seasonYear - 1} оны архивыг үзнэ үү.'
                                : 'Тоглолтын оноог доороос үзнэ үү. Доорх товчоор ${state.seasonYear - 1} оны архивыг үзнэ үү.')
                          : 'Компанийн HR нэвтэрч багийн нэр, ангилал, ахлагч, утас болон тоглогчдын нэрсээ оруулна. МАЗХ админ бүртгэлийг батална.',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.65,
                        color: Color(0xFF8290A4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE9EDF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📅  Хугацаа: ${info.date}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF6A7E94)),
              ),
              const SizedBox(height: 13),
              Text(
                '📍  Байршил: ${info.venue}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF6A7E94)),
              ),
            ],
          ),
        ),
        if (mine.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 17),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE7EDF3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Манай байгууллагын илгээсэн багууд',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                for (final r in mine)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.teamName,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${r.gender} · ${r.players.length} тоглогч',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF8795A6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(
                          label: statusName(r.status),
                          badge: badgeClass(r.status),
                        ),
                        if (r.status == 'pending') ...[
                          const SizedBox(width: 6),
                          SoftButton(
                            label: 'Засах',
                            onPressed: () => showRegisterDialog(
                              context,
                              eventId: r.eventId,
                              registration: r,
                              sportKind: r.sportKind,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton(
            onPressed: () {
              if (completed) {
                state.setSportYear(state.seasonYear - 1);
              } else {
                registerSport(context, type.id);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: completed
                  ? const Color(0xFFE7EEF7)
                  : const Color(0xFFFFC356),
              foregroundColor: completed
                  ? const Color(0xFF23486E)
                  : const Color(0xFF142743),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              completed
                  ? '${state.seasonYear - 1} оны архив үзэх'
                  : (state.session.isGuest
                        ? 'HR эрхээр нэвтэрч баг бүртгүүлэх'
                        : 'Баг бүртгүүлэх'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (matches.isNotEmpty) _LiveMatches(matches: matches),
      ],
    );
  }
}

class _LiveMatches extends StatelessWidget {
  final List<SportMatch> matches;
  const _LiveMatches({required this.matches});

  @override
  Widget build(BuildContext context) {
    // Багийн нэрийг сервер батлагдсан бүртгэлээс бөглөж өгдөг
    String nameOf(String name) => name.isEmpty ? 'Бүртгэлгүй баг' : name;

    const labels = {
      'zones': 'Зоны тоглолт',
      'quarter': 'Шөвгийн 8',
      'semi': 'Шөвгийн 4',
      'final': 'Финал',
    };

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: 'Тоглолтын оноо / хуваарь'),
          for (final stage in ['zones', 'quarter', 'semi', 'final'])
            if (matches.any((m) => m.stage == stage))
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFE5EBF2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels[stage]!,
                      style: const TextStyle(
                        color: Color(0xFF1A405F),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    for (final m in matches.where((x) => x.stage == stage))
                      Padding(
                        padding: const EdgeInsets.only(top: 11),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nameOf(m.teamA),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${m.zone} ${m.when}',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Color(0xFF8FA0B2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${m.scoreA} : ${m.scoreB}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF143B59),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    nameOf(m.teamB),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    m.scoreA > m.scoreB
                                        ? 'Эхний баг хожсон'
                                        : m.scoreB > m.scoreA
                                        ? 'Хоёр дахь баг хожсон'
                                        : 'Тэнцсэн',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Color(0xFF8FA0B2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// Өмнөх оны архив: серверт оруулсан тоглолтууд, байхгүй бол v12-ийн мэдээлэл
class _History extends StatelessWidget {
  final SportType type;
  const _History({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final matches = state.sportSeason(type.id, state.sportYear)?.matches ?? [];
    return LoadGate(
      load: state.loadState('sports:${state.sportYear}'),
      isEmpty: matches.isEmpty,
      empty: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE7EDF4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${state.sportYear} оны ${type.name} — Архив',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 9),
            const Text(
              'Зоны тоглолт, онооны хүснэгт болон bracket-ийн албан ёсны мэдээлэл хараахан нийтлэгдээгүй байна.',
              style: TextStyle(
                fontSize: 11,
                height: 1.65,
                color: Color(0xFF8290A4),
              ),
            ),
          ],
        ),
      ),
      onRetry: () => state.loadSports(state.sportYear),
      children: [_LiveMatches(matches: matches)],
    );
  }
}
