import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../theme.dart';
import 'event_detail_screen.dart';
import 'events_screen.dart';
import 'home_screen.dart';
import 'members_screen.dart';
import 'news_screen.dart';
import 'profile_screen.dart';
import 'sport_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: PopScope(
        canPop: state.activeEvent == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) state.backEvent();
        },
        child: Scaffold(
          backgroundColor: MraColors.surface,
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(
                key: ValueKey(
                  '${state.activeEvent}-${state.sportKind}-${state.currentTab}',
                ),
                child: _body(state),
              ),
            ),
          ),
          bottomNavigationBar: const _TabBar(),
        ),
      ),
    );
  }

  Widget _body(AppState state) {
    if (state.activeEvent == 'ev-sports') return const SportScreen();
    if (state.activeEvent != null) {
      final event = state.eventById(state.activeEvent);
      if (event != null) return EventDetailScreen(event: event);
    }
    switch (state.currentTab) {
      case 'events':
        return const EventsScreen();
      case 'members':
        return const MembersScreen();
      case 'news':
        return const NewsScreen();
      case 'profile':
        return const ProfileScreen();
      default:
        return const HomeScreen();
    }
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Material(
      color: Colors.white.withValues(alpha: 0.98),
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: MraColors.line)),
          ),
          padding: const EdgeInsets.fromLTRB(7, 8, 7, 10),
          child: Row(
            children: [
              _Tab(
                label: 'Нүүр',
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                selected:
                    state.activeEvent == null && state.currentTab == 'home',
                onTap: () => state.showTab('home'),
              ),
              _Tab(
                label: 'Event',
                icon: Icons.calendar_month_outlined,
                activeIcon: Icons.calendar_month,
                selected:
                    state.activeEvent == null && state.currentTab == 'events',
                onTap: () => state.showTab('events'),
              ),
              _Tab(
                label: 'Гишүүнчлэл',
                icon: Icons.groups_outlined,
                activeIcon: Icons.groups,
                selected:
                    state.activeEvent == null && state.currentTab == 'members',
                onTap: () => state.showTab('members'),
              ),
              _Tab(
                label: 'Мэдээ',
                icon: Icons.notifications_none_rounded,
                activeIcon: Icons.notifications_rounded,
                selected:
                    state.activeEvent == null && state.currentTab == 'news',
                onTap: () => state.showTab('news'),
                badge: state.db.notices.isNotEmpty,
              ),
              _Tab(
                label: 'Миний',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                selected:
                    state.activeEvent == null && state.currentTab == 'profile',
                onTap: () => state.showTab('profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final bool badge;
  final VoidCallback onTap;
  const _Tab({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF153B66) : const Color(0xFF8794A6);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 35,
                  height: 33,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFEAF1FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    selected ? activeIcon : icon,
                    size: 21,
                    color: color,
                  ),
                ),
                if (badge)
                  Positioned(
                    top: 0,
                    right: 1,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: MraColors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
