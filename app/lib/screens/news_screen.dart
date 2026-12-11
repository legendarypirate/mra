import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/ui.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final notices = state.visibleNotices();
    return RefreshList(
      onRefresh: state.loadNotices,
      children: [
        const PageHeader(),
        const SectionTitle(title: 'Сүүлийн мэдэгдлүүд'),
        LoadGate(
          load: state.loadState('notices'),
          isEmpty: notices.isEmpty,
          empty: const EmptyState(emoji: '📰', text: 'Одоогоор мэдэгдэл алга.'),
          onRetry: state.loadNotices,
          children: [for (final n in notices) NoticePreview(notice: n)],
        ),
        const SectionTitle(title: 'Албан эх сурвалж'),
        MenuCard(
          children: [
            MenuRow(
              icon: Icons.description_outlined,
              title: 'МАЗХ албан ёсны сайт',
              subtitle: 'mra.mn — мэдээ, сэтгүүл, сургалт',
              onTap: () => _open(context, state, 'https://mra.mn/'),
            ),
            MenuRow(
              icon: Icons.campaign_outlined,
              title: 'Facebook хуудас',
              subtitle: 'Монголын Авто Замчдын Холбоо',
              onTap: () => _open(
                context,
                state,
                'https://www.facebook.com/1691860624362646/',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context, AppState state, String url) async {
    final ok = await state.openUrl(url);
    if (!ok && context.mounted) showToast(context, 'Зөвшөөрөгдөөгүй холбоос');
  }
}
