import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../sport_demo.dart';
import '../widgets/ui.dart';
import 'dialogs.dart';

class SportScreen extends StatelessWidget {
  const SportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final type = sportById(state.sportKind);
    return ListView(
      padding: EdgeInsets.zero,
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
            year: 2026,
            caption: 'Бүртгэл, мэдээ',
            selected: state.sportYear == 2026,
            onTap: () => state.setSportYear(2026),
          ),
          _YearBtn(
            year: 2025,
            caption: 'Зон, үр дүн / Демо',
            selected: state.sportYear == 2025,
            onTap: () => state.setSportYear(2025),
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
    final year2026 = state.sportYear == 2026;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _YearSwitch(),
        Text(
          year2026 ? 'ЭНЭ ЖИЛИЙН ХӨТӨЛБӨР' : '2025 ОНЫ АРХИВ',
          style: const TextStyle(
            fontSize: 9,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w900,
            color: Color(0xFFB1802D),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          year2026 ? '4 спортын төрөл' : 'Демо тэмцээний үр дүн',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          year2026
              ? 'Биллиард, дартс дууссан. Сагс болон волейболд багийн бүртгэлийн демо нээлттэй.'
              : '2025 оны жишээ тоглолтын оноо, 4 зон, шалгарсан 8 баг, хасагдах шатны явцыг сонгоод үзээрэй.',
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
    final year2025 = state.sportYear == 2025;
    final open = state.sportState(type.id) == 'open';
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
                        ? 'Зон • Оноо • Bracket'
                        : (open
                              ? 'Багийн бүртгэл · Демо'
                              : '2026 оны тэмцээн дууссан'),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF8C99A8),
                      height: 1.45,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      StatusPill(
                        label: year2025
                            ? '2025 / Демо'
                            : (open ? 'Бүртгэл · Демо' : 'Дууссан'),
                        badge: year2025 ? 'blue' : (open ? 'green' : 'gray'),
                      ),
                      const Spacer(),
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2026 · БАГИЙН БҮРТГЭЛ',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFB1802D),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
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
                '● Демо нээлттэй',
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
                              ? state.db.registrations.where(
                                  (r) =>
                                      r.eventId == 'ev-sports' &&
                                      r.companyId == state.session.companyId &&
                                      r.sportKind == t.id,
                                )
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
  if (!['basketball', 'volleyball'].contains(sportId) ||
      state.sportState(sportId) != 'open') {
    showToast(context, 'Энэ спортын тэмцээн дууссан.');
    return;
  }
  final reason = state.registerBlockReason('ev-sports', sportId);
  if (reason == 'guest') {
    state.pendingEvent = 'ev-sports';
    state.pendingSport = sportId;
    showToast(context, 'Бүртгүүлэхийн тулд HR эрхээр нэвтэрнэ үү.');
    await showLoginDialog(context);
    return;
  }
  if (reason != null) {
    showToast(context, reason);
    return;
  }
  await showRegisterDialog(context, eventId: 'ev-sports', sportKind: sportId);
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
                    '${state.sportYear} ОНЫ ${state.sportYear == 2025 ? 'ТУРШИЛТЫН АРХИВ' : 'АРГА ХЭМЖЭЭ'}',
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
        if (state.sportYear == 2025)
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
        ? state.db.registrations
              .where(
                (r) =>
                    r.companyId == state.session.companyId &&
                    r.eventId == 'ev-sports' &&
                    r.sportKind == type.id,
              )
              .toList()
        : <Registration>[];
    final matches = state.db.sportMatches[type.id] ?? [];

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
                    const Text(
                      'МАЗХ · 2026',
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
                      label: completed ? 'Дууссан' : 'Бүртгэл · Демо',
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
                          ? '2026 оны тэмцээн дууссан'
                          : 'Баг бүртгүүлэх боломжтой · Демо',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      completed
                          ? 'Албан ёсны 2026 оны багийн оноо, тэмцээний үр дүн оруулаагүй. Доорх товчоор 2025 оны жишиг bracket болон зон үзнэ үү.'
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
                state.setSportYear(2025);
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
                  ? '2025 оны демо үр дүн үзэх'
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
    final state = AppScope.of(context);
    String nameOf(String id) {
      for (final r in state.db.registrations) {
        if (r.id == id) return r.teamName;
      }
      return 'Бүртгэлгүй баг';
    }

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

class _History extends StatelessWidget {
  final SportType type;
  const _History({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final data = sportResults[type.id]!;
    final group = data.groups.firstWhere((g) => g.letter == state.sportZone);
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          margin: const EdgeInsets.only(bottom: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6E4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEDD5A4)),
          ),
          child: const Text(
            '✦ 2025 ОНЫ ЗОХИОМОЛ ДЕМО ҮР ДҮН — МАЗХ-НЫ АЛБАН ЁСНЫ МЭДЭЭЛЭЛ БИШ',
            style: TextStyle(
              color: Color(0xFFA27229),
              fontSize: 9,
              height: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Row(
          children: const [
            Expanded(child: _Stat('12', 'Баг')),
            SizedBox(width: 7),
            Expanded(child: _Stat('4', 'Зон')),
            SizedBox(width: 7),
            Expanded(child: _Stat('8', 'Шалгарсан')),
            SizedBox(width: 7),
            Expanded(child: _Stat('1', 'Аварга')),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE9EEF5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _SubNav(
                label: '▦ Зоны тоглолтууд',
                selected: state.sportStage == 'zones',
                onTap: () => state.setSportStage('zones'),
              ),
              _SubNav(
                label: '🏆 Bracket / Плэйофф',
                selected: state.sportStage == 'bracket',
                onTap: () => state.setSportStage('bracket'),
              ),
            ],
          ),
        ),
        if (state.sportStage == 'zones') ...[
          const SizedBox(height: 14),
          Row(
            children: [
              for (final g in data.groups)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () => state.setSportZone(g.letter),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: state.sportZone == g.letter
                              ? const Color(0xFF183D67)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: state.sportZone == g.letter
                                ? const Color(0xFF183D67)
                                : const Color(0xFFE4EAF2),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${g.letter} Зон',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: state.sportZone == g.letter
                                ? Colors.white
                                : const Color(0xFF6C7E94),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _ZoneTable(group: group),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: () => state.setSportStage('bracket'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFC356),
                foregroundColor: const Color(0xFF142743),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Шалгарсан 8 багийн bracket харах',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          ),
        ] else
          _Bracket(data: data),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String n;
  final String label;
  const _Stat(this.n, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7ECF2)),
      ),
      child: Column(
        children: [
          Text(
            n,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E456E),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: Color(0xFF93A0AF)),
          ),
        ],
      ),
    );
  }
}

class _SubNav extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SubNav({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF193A64).withValues(alpha: 0.09),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: selected
                  ? const Color(0xFF1B4168)
                  : const Color(0xFF64778E),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoneTable extends StatelessWidget {
  final SportGroup group;
  const _ZoneTable({required this.group});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE2ECF9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                group.letter,
                style: const TextStyle(
                  color: Color(0xFF205384),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${group.letter} ЗОН',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  '3 баг · 3 тоглолт · шилдэг 2 шалгарна',
                  style: TextStyle(fontSize: 10, color: Color(0xFF90A0B1)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE7EDF3)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: const BoxDecoration(
                  color: Color(0xFFEDF2F8),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                ),
                child: const Row(
                  children: [
                    _Th('#', flex: 1),
                    _Th('Баг', flex: 5, align: TextAlign.left),
                    _Th('Т', flex: 1),
                    _Th('Х', flex: 1),
                    _Th('Хд', flex: 1),
                    _Th('О', flex: 2),
                  ],
                ),
              ),
              for (var i = 0; i < group.standings.length; i++)
                Container(
                  color: i < 2 ? const Color(0xFFF4FAF7) : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      _Td('${i + 1}', flex: 1),
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.standings[i].team.name,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                group.standings[i].team.id,
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF9AA7B5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _Td(
                        '${group.standings[i].w + group.standings[i].l}',
                        flex: 1,
                      ),
                      _Td('${group.standings[i].w}', flex: 1),
                      _Td('${group.standings[i].l}', flex: 1),
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${group.standings[i].pts}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (i < 2)
                                  const TextSpan(
                                    text: ' ✓',
                                    style: TextStyle(
                                      color: Color(0xFF1A9D74),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            '✓ Хасагдах шатанд шалгарсан · Ялалт = 3 оноо (демо)',
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFF8796A6),
              height: 1.5,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 22, bottom: 10),
          child: Text(
            'Зоны тоглолтын оноо',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ),
        for (final g in group.games) _Fixture(game: g),
      ],
    );
  }
}

class _Th extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign align;
  const _Th(this.text, {this.flex = 1, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: align,
        style: const TextStyle(
          color: Color(0xFF75869A),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Td extends StatelessWidget {
  final String text;
  final int flex;
  const _Td(this.text, {this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10),
      ),
    );
  }
}

class _Fixture extends StatelessWidget {
  final SportGame game;
  const _Fixture({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EDF2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.a.name,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  game.a.id,
                  style: const TextStyle(fontSize: 9, color: Color(0xFFA0AAB6)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF3FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text.rich(
              TextSpan(
                style: const TextStyle(color: Color(0xFF133956)),
                children: [
                  TextSpan(
                    text: '${game.sa}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(
                    text: ' : ',
                    style: TextStyle(fontSize: 10, color: Color(0xFF8B9FB5)),
                  ),
                  TextSpan(
                    text: '${game.sb}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  game.b.name,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  game.b.id,
                  style: const TextStyle(fontSize: 9, color: Color(0xFFA0AAB6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bracket extends StatelessWidget {
  final SportArchive data;
  const _Bracket({required this.data});

  @override
  Widget build(BuildContext context) {
    Widget match(SportGame g) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDFE8F1)),
        ),
        child: Column(
          children: [
            _BracketTeam(name: g.a.name, score: g.sa, winner: true),
            const Divider(height: 1, color: Color(0xFFEFF3F6)),
            _BracketTeam(name: g.b.name, score: g.sb, winner: false),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF8F2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '✓ ${g.a.name} дараагийн шатанд',
                style: const TextStyle(fontSize: 8, color: Color(0xFF238A68)),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 15),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE9F1FA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Text('🏁', style: TextStyle(fontSize: 22)),
              SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Зоноос плэйофф руу',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '4 зоны эхний 2 баг = нийт 8 баг. 1/4 → 1/2 → Финал. Хожсон баг дараагийн шатанд шалгарна.',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF738AA0),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE6EBF2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Зоноос шалгарсан багууд',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              for (final g in data.groups)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 50,
                        child: Text(
                          '${g.letter} ЗОН',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF7B8FA6),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          g.standings
                              .take(2)
                              .map((x) => x.team.name)
                              .join('   '),
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF294768),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDFE8F2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 180,
                  child: Column(
                    children: [
                      const _RoundTitle('Шөвгийн 8', '1/4 финал'),
                      ...data.qf.map(match),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 180,
                  child: Column(
                    children: [
                      const _RoundTitle('Шөвгийн 4', 'Хагас финал'),
                      const SizedBox(height: 40),
                      ...data.sf.map(match),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 180,
                  child: Column(
                    children: [
                      const _RoundTitle('Шигшээ', 'Финал'),
                      const SizedBox(height: 90),
                      match(data.finalMatch),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Text(
          '⇄ Bracket-ийг хажуу тийш гүйлгэж бүтнээр нь үзээрэй',
          style: TextStyle(fontSize: 10, color: Color(0xFF8B9CAF)),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1B3F64), Color(0xFF244F72)],
            ),
          ),
          child: Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 47)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '2025 ОНЫ ДЕМО АВАРГА',
                      style: TextStyle(
                        color: Color(0xFFEECF93),
                        fontSize: 9,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data.champion.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Зоны шат → Шөвгийн 8 → Шөвгийн 4 → Финал',
                      style: TextStyle(color: Color(0xFFB6CBDF), fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE9EDF2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🥉 3-р байрын тоглолт',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              _Fixture(game: data.bronze),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundTitle extends StatelessWidget {
  final String title;
  final String sub;
  const _RoundTitle(this.title, this.sub);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF173A62),
            ),
          ),
          Text(
            sub,
            style: const TextStyle(fontSize: 9, color: Color(0xFF8FA0B3)),
          ),
        ],
      ),
    );
  }
}

class _BracketTeam extends StatelessWidget {
  final String name;
  final int score;
  final bool winner;
  const _BracketTeam({
    required this.name,
    required this.score,
    required this.winner,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: winner ? FontWeight.w800 : FontWeight.w500,
                color: winner
                    ? const Color(0xFF164A72)
                    : const Color(0xFF8E9EB1),
              ),
            ),
          ),
          Text(
            '$score',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: winner ? const Color(0xFF164A72) : const Color(0xFF8E9EB1),
            ),
          ),
        ],
      ),
    );
  }
}
