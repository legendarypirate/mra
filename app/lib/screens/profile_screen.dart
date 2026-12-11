import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/ui.dart';
import 'dialogs.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final company = state.currentCompany();
    final title = state.session.isGuest
        ? 'Зочин хэрэглэгч'
        : (company?.name ?? 'HR хэрэглэгч');
    final subtitle = state.session.isGuest
        ? 'Нэвтрэхгүйгээр мэдээлэл үзэх эрхтэй'
        : 'Компанийн хүний нөөцийн эрх';
    final regs = state.myRegs();

    return RefreshList(
      onRefresh: () => Future.wait([state.loadMe(), state.loadRegistrations()]),
      children: [
        const PageHeader(),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF122A4C), Color(0xFF29517A)],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 53,
                height: 53,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1B74B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  title.characters.first,
                  style: const TextStyle(
                    color: Color(0xFF142642),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFFC3D4E7),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (state.session.isGuest)
          ContentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Компанийн HR нэвтрэлт',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Гишүүн байгууллагуудын HR эрхийг МАЗХ-ны админ олгоно. Нэвтэрсний дараа тэмцээнд баг, аялалд төлөөлөгч бүртгүүлэх боломжтой.',
                  style: TextStyle(
                    color: Color(0xFF65758C),
                    fontSize: 12,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 12),
                GoldButton(
                  label: 'Нэвтрэх',
                  icon: Icons.login,
                  onPressed: () => showLoginDialog(context),
                ),
              ],
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(top: 21, bottom: 13),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Миний бүртгэлүүд',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                StatusPill(label: '${regs.length} бүртгэл', badge: 'blue'),
              ],
            ),
          ),
          LoadGate(
            load: state.loadState('regs'),
            isEmpty: regs.isEmpty,
            empty: EmptyState(
              emoji: '📋',
              text: 'Та одоогоор арга хэмжээнд бүртгүүлээгүй байна.',
              child: GoldButton(
                label: 'Event үзэх',
                wide: false,
                onPressed: () => state.showTab('events'),
              ),
            ),
            onRetry: state.loadRegistrations,
            children: [for (final r in regs) _RegCard(registration: r)],
          ),
        ],
        MenuCard(
          children: [
            MenuRow(
              icon: Icons.credit_card_outlined,
              title: 'Гишүүнчлэл, жилийн татвар',
              subtitle: 'Компанийн мэдээлэл, төлбөрийн төлөв',
              onTap: () => state.showTab('members'),
            ),
            MenuRow(
              icon: Icons.notifications_none,
              title: 'Мэдэгдэл',
              subtitle: 'Холбооны шинэ зар, мэдээлэл',
              onTap: () => state.showTab('news'),
            ),
            MenuRow(
              icon: Icons.info_outline,
              title: 'Холбоо барих',
              subtitle: 'МАЗХ — 70113288 · info@mra.mn',
              onTap: () => showContactDialog(context),
            ),
            if (!state.session.isGuest)
              MenuRow(
                icon: Icons.logout,
                title: 'Системээс гарах',
                subtitle: 'Зочин горим руу шилжих',
                onTap: () {
                  state.logout();
                  showToast(context, 'Системээс гарлаа');
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _RegCard extends StatelessWidget {
  final Registration registration;
  const _RegCard({required this.registration});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final event = state.eventById(registration.eventId);
    final sport = sportById(registration.sportKind);
    final pending = registration.status == 'pending';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE6EBF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event?.title ??
                      (registration.eventTitle.isEmpty
                          ? 'Арга хэмжээ'
                          : registration.eventTitle),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPill(
                label: statusName(registration.status),
                badge: badgeClass(registration.status),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            registration.teamName.isEmpty
                ? 'Төлөөлөгчид'
                : registration.teamName,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          if (registration.sportKind != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${sport?.name ?? registration.sportKind} · ${registration.sportYear ?? state.seasonYear}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF77869B)),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            '${registration.gender} · ${registration.players.length} хүн · ${registration.createdAt}',
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF8592A2),
              height: 1.6,
            ),
          ),
          if (registration.adminNote.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: registration.status == 'rejected'
                    ? const Color(0xFFFFF0F1)
                    : const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'МАЗХ-ын тайлбар: ${registration.adminNote}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF4B5E75),
                  height: 1.5,
                ),
              ),
            ),
          if (pending) ...[
            const SizedBox(height: 11),
            Row(
              children: [
                SoftButton(
                  label: 'Засах',
                  icon: Icons.edit_outlined,
                  onPressed: () => showRegisterDialog(
                    context,
                    eventId: registration.eventId,
                    registration: registration,
                    sportKind: registration.sportKind,
                  ),
                ),
                const SizedBox(width: 6),
                DangerButton(
                  label: 'Цуцлах',
                  icon: Icons.delete_outline,
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Бүртгэл цуцлах'),
                        content: const Text('Энэ бүртгэлийг цуцлах уу?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Үгүй'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Тийм'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      final error = await state.cancelRegistration(
                        registration.id,
                      );
                      if (context.mounted) {
                        showToast(context, error ?? 'Бүртгэл цуцлагдлаа');
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
