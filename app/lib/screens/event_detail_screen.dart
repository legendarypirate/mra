import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'dialogs.dart';

class EventDetailScreen extends StatelessWidget {
  final MraEvent event;
  const EventDetailScreen({super.key, required this.event});

  Future<void> _register(BuildContext context, AppState state) async {
    final reason = state.registerBlockReason(event.id);
    if (reason == 'guest') {
      state.pendingEvent = event.id;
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
    await showRegisterDialog(context, eventId: event.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final mine = state.session.isHr
        ? state.regsForEvent(event.id)
        : <Registration>[];
    final actionText = event.category == 'sport'
        ? 'Багаа бүртгүүлэх'
        : event.status == 'interest'
        ? 'Сонирхол илгээх'
        : 'Төлөөлөгч бүртгүүлэх';
    final asset = eventArtAsset(event);
    final load = state.loadState('event:${event.id}');

    return RefreshList(
      padding: EdgeInsets.zero,
      onRefresh: () =>
          Future.wait([state.loadEvent(event.id), state.loadRegistrations()]),
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 208),
          decoration: BoxDecoration(
            gradient: themeGradient(event.theme),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(26),
            ),
          ),
          child: Stack(
            children: [
              const GlowCircles(),
              if (asset != null)
                Positioned(
                  right: 0,
                  top: 25,
                  width: 145,
                  height: 160,
                  child: IgnorePointer(
                    child: Image.asset(asset, fit: BoxFit.contain),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(21, 19, 21, 23),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BackButton(onTap: state.backEvent),
                    const SizedBox(height: 29),
                    SizedBox(
                      width: 263,
                      child: Text(
                        event.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    SizedBox(
                      width: 230,
                      child: Text(
                        event.subtitle,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (load.error != null)
                ErrorBlock(
                  message: load.error!,
                  onRetry: () => state.loadEvent(event.id),
                  compact: true,
                ),
              Row(
                children: [
                  StatusPill(
                    label: statusName(event.status),
                    badge: badgeClass(event.status),
                  ),
                  if (event.demo) ...[
                    const SizedBox(width: 8),
                    const DemoRibbon(),
                  ],
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.calendar_today_outlined,
                      label: 'Хугацаа',
                      value: event.date,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.place_outlined,
                      label: 'Байршил',
                      value: event.venue,
                    ),
                  ),
                ],
              ),
              ContentCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Тухай',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      event.details.isEmpty ? event.summary : event.details,
                      style: const TextStyle(
                        color: Color(0xFF65758C),
                        height: 1.75,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              ContentCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Нөхцөл, заавар',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      event.requirements.isEmpty
                          ? 'Дэлгэрэнгүй мэдээллийг зохион байгуулагчаас авна уу.'
                          : event.requirements,
                      style: const TextStyle(
                        color: Color(0xFF65758C),
                        height: 1.75,
                        fontSize: 12,
                      ),
                    ),
                    if (event.requiresDues)
                      Container(
                        margin: const EdgeInsets.only(top: 15),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF5DF),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: const Color(0xFFFFE6AC)),
                        ),
                        child: const Text(
                          'Энэхүү арга хэмжээнд оролцохын өмнө тухайн жилийн татвар баталгаажсан байх шаардлагатай.',
                          style: TextStyle(
                            color: Color(0xFF825F25),
                            fontSize: 11,
                            height: 1.55,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (mine.isNotEmpty)
                ContentCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Манай байгууллагын бүртгэл',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      for (final r in mine) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.teamName.isEmpty
                                          ? (r.gender.isEmpty
                                                ? 'Төлөөлөгчид'
                                                : r.gender)
                                          : r.teamName,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${r.gender}, ${r.players.length} хүн',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF77869B),
                                      ),
                                    ),
                                    if (r.adminNote.isNotEmpty)
                                      Text(
                                        'МАЗХ: ${r.adminNote}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF825F25),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              StatusPill(
                                label: statusName(r.status),
                                badge: badgeClass(r.status),
                              ),
                            ],
                          ),
                        ),
                        if (r.status == 'pending')
                          SoftButton(
                            label: 'Засах',
                            icon: Icons.edit_outlined,
                            onPressed: () => showRegisterDialog(
                              context,
                              eventId: r.eventId,
                              registration: r,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 17),
              if (state.canRegister(event)) ...[
                Row(
                  children: [
                    Expanded(
                      child: GoldButton(
                        label: actionText,
                        icon: Icons.send_outlined,
                        onPressed: () => _register(context, state),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () async {
                          await state.shareEvent(event);
                          if (context.mounted) {
                            showToast(
                              context,
                              'Арга хэмжээний мэдээлэл хууллаа',
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2E7EF)),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Icon(
                          Icons.ios_share,
                          size: 18,
                          color: Color(0xFF263F5E),
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.session.isGuest)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'Бүртгүүлэхийн тулд байгууллагын HR эрхээр нэвтэрнэ үү. Мэдээллийг зочин үзэх боломжтой.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF77869B),
                        height: 1.65,
                      ),
                    ),
                  ),
              ] else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5DF),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: const Color(0xFFFFE6AC)),
                  ),
                  child: Text(
                    event.status == 'closed'
                        ? 'Бүртгэл хаагдсан байна.'
                        : event.status == 'completed'
                        ? 'Энэ арга хэмжээ дууссан байна.'
                        : 'Одоогоор бүртгэл нээгдээгүй байна.',
                    style: const TextStyle(
                      color: Color(0xFF825F25),
                      fontSize: 11,
                      height: 1.55,
                    ),
                  ),
                ),
              if (event.source.isNotEmpty) ...[
                const SizedBox(height: 12),
                GhostButton(
                  label: 'Эх сурвалж үзэх',
                  icon: Icons.chevron_right,
                  onPressed: () async {
                    final ok = await state.openUrl(event.source);
                    if (!ok && context.mounted) {
                      showToast(context, 'Зөвшөөрөгдөөгүй холбоос');
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.32)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: const SizedBox(
          width: 35,
          height: 35,
          child: Icon(Icons.chevron_left, color: Colors.white),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 83),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MraColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: const Color(0xFF8494A9)),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF8494A9),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
