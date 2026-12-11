import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'dialogs.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final featured = state.featuredEvents();
    final hero = featured.isEmpty
        ? (state.events.isEmpty ? null : state.events.first)
        : featured[state.heroIndex % featured.length];
    final upcoming = state.events
        .where((e) => e.status != 'completed')
        .take(3)
        .toList();
    final eventsLoad = state.loadState('events');

    return RefreshList(
      onRefresh: state.refreshAll,
      children: [
        const PageHeader(),
        if (hero == null)
          LoadGate(
            load: eventsLoad,
            isEmpty: true,
            empty: const EmptyState(
              emoji: '📅',
              text: 'Одоогоор арга хэмжээ нийтлэгдээгүй байна.',
            ),
            onRetry: state.loadEvents,
            children: const [],
          )
        else
          HeroCard(event: hero, onTap: () => state.showEvent(hero.id)),
        const SizedBox(height: 11),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < featured.length; i++)
              GestureDetector(
                onTap: () => state.setHero(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: state.heroIndex == i ? 22 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: state.heroIndex == i
                        ? MraColors.gold
                        : const Color(0xFFDBE2EB),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
          ],
        ),
        const SectionTitle(title: 'Шууд үйлчилгээ'),
        Row(
          children: [
            _Quick(
              icon: Icons.calendar_month_outlined,
              label: 'Арга хэмжээ',
              color: const Color(0xFFFFF3DD),
              iconColor: const Color(0xFFCC8923),
              onTap: () => state.showTab('events'),
            ),
            _Quick(
              icon: Icons.credit_card_outlined,
              label: 'Гишүүний татвар',
              color: const Color(0xFFE4F7EF),
              iconColor: const Color(0xFF21896D),
              onTap: () => state.showTab('members'),
            ),
            _Quick(
              icon: Icons.emoji_events_outlined,
              label: 'Миний бүртгэл',
              color: const Color(0xFFECF2FE),
              iconColor: const Color(0xFF355DA3),
              onTap: () {
                state.showTab('profile');
                if (state.session.isGuest) showLoginDialog(context);
              },
            ),
            _Quick(
              icon: Icons.apartment_outlined,
              label: 'Байгууллагууд',
              color: const Color(0xFFFFEDF0),
              iconColor: const Color(0xFFD25768),
              onTap: () => state.showTab('members'),
            ),
          ],
        ),
        SectionTitle(
          title: 'Ойрын арга хэмжээ',
          action: 'Бүгдийг үзэх',
          onAction: () => state.showTab('events'),
        ),
        if (hero != null)
          LoadGate(
            load: eventsLoad,
            isEmpty: upcoming.isEmpty,
            empty: const EmptyState(
              emoji: '📅',
              text: 'Ойрын арга хэмжээ алга.',
            ),
            onRetry: state.loadEvents,
            children: [
              for (final e in upcoming)
                EventCard(event: e, onTap: () => state.showEvent(e.id)),
            ],
          ),
        SectionTitle(
          title: 'Шинэ мэдээлэл',
          action: 'Бүгдийг үзэх',
          onAction: () => state.showTab('news'),
        ),
        LoadGate(
          load: state.loadState('notices'),
          isEmpty: state.notices.isEmpty,
          empty: const EmptyState(emoji: '📰', text: 'Шинэ мэдээлэл алга.'),
          onRetry: state.loadNotices,
          children: [
            for (final n in state.notices.take(2)) NoticePreview(notice: n),
          ],
        ),
      ],
    );
  }
}

class _Quick extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;
  const _Quick({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(5, 12, 5, 12),
              child: Column(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF273A52),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
