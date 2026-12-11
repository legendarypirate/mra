import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/ui.dart';
import 'dialogs.dart';
import 'events_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final company = state.currentCompany();
    final dues = state.fee(state.memberYear);
    final due = state.dueSummary();
    final companies = state.filteredCompanies();
    final meLoad = state.loadState('me');

    return RefreshList(
      onRefresh: () => Future.wait([state.loadMe(), state.loadCompanies()]),
      children: [
        const PageHeader(),
        if (state.session.isHr && (company == null || !meLoad.loaded))
          LoadGate(
            load: meLoad,
            isEmpty: true,
            empty: const SizedBox.shrink(),
            onRetry: state.loadMe,
            children: const [],
          )
        else if (state.session.isHr && company != null) ...[
          if (meLoad.error != null)
            ErrorBlock(
              message: meLoad.error!,
              onRetry: state.loadMe,
              compact: true,
            ),
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF152D4D), Color(0xFF274E74)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -88,
                  top: -60,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.03),
                        width: 26,
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            company.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.apartment_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Text(
                      '${state.memberYear} оны гишүүний татвар',
                      style: const TextStyle(
                        color: Color(0xFFB4C9E0),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      money(dues.amount),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 13),
                    StatusPill(
                      label: feeLabel(dues.status),
                      badge: badgeClass(dues.status),
                    ),
                    const SizedBox(height: 13),
                    _DuesMeta(label: 'Сүүлд төлсөн', value: due.last),
                    const SizedBox(height: 8),
                    _DuesMeta(
                      label: 'Дараагийн төлөх хугацаа',
                      value: due.next,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Татварын түүх',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                Row(
                  children: [
                    for (final year in [
                      state.seasonYear - 1,
                      state.seasonYear,
                      state.seasonYear + 1,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(left: 7),
                        child: GestureDetector(
                          onTap: () => state.setMemberYear(year),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: state.memberYear == year
                                  ? const Color(0xFF152D4E)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: state.memberYear == year
                                    ? const Color(0xFF152D4E)
                                    : const Color(0xFFE5EAF1),
                              ),
                            ),
                            child: Text(
                              '$year',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: state.memberYear == year
                                    ? Colors.white
                                    : const Color(0xFF718097),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (dues.amount > 0)
            ContentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Дүн: ',
                          style: TextStyle(
                            color: Color(0xFF65758C),
                            fontSize: 12,
                            height: 1.75,
                          ),
                        ),
                        TextSpan(
                          text: money(dues.amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Төлөв: ',
                          style: TextStyle(
                            color: Color(0xFF65758C),
                            fontSize: 12,
                            height: 1.75,
                          ),
                        ),
                        TextSpan(
                          text: feeLabel(dues.status),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (dues.reference.isNotEmpty)
                    Text(
                      dues.reference,
                      style: const TextStyle(
                        color: Color(0xFF65758C),
                        fontSize: 12,
                        height: 1.75,
                      ),
                    ),
                  if (dues.status == 'pending')
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5DF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFE6AC)),
                      ),
                      child: Text(
                        'Илгээсэн баримт МАЗХ-д хянагдаж байна'
                        '${dues.paidDate.isEmpty ? '' : ' (төлсөн огноо: ${dues.paidDate})'}.',
                        style: const TextStyle(
                          color: Color(0xFF825F25),
                          fontSize: 11,
                          height: 1.6,
                        ),
                      ),
                    )
                  else if (dues.status != 'paid') ...[
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Дараагийн төлөх хугацаа: ',
                            style: TextStyle(
                              color: Color(0xFF65758C),
                              fontSize: 12,
                              height: 1.75,
                            ),
                          ),
                          TextSpan(
                            text: due.next,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GoldButton(
                      label: 'Төлсөн баримт мэдүүлэх',
                      icon: Icons.send_outlined,
                      onPressed: () => showReceiptDialog(context),
                    ),
                  ] else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBDFF7)),
                      ),
                      child: const Text(
                        '✓ Төлбөр баталгаажсан.',
                        style: TextStyle(
                          color: Color(0xFF345C87),
                          fontSize: 11,
                          height: 1.6,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ] else
          ContentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Гишүүний үйлчилгээ',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Гишүүн байгууллагын HR нэвтэрснээр жилийн татварын дүн, төлөв болон төлбөрийн мэдээллээ харна.',
                  style: TextStyle(
                    color: Color(0xFF65758C),
                    fontSize: 12,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 12),
                GoldButton(
                  label: 'HR эрхээр нэвтрэх',
                  icon: Icons.login,
                  onPressed: () => showLoginDialog(context),
                ),
              ],
            ),
          ),
        SectionTitle(
          title: 'Гишүүн байгууллагууд',
          action: 'Албан жагсаалт',
          onAction: () async {
            final ok = await state.openUrl('https://mra.mn/?page_id=1606');
            if (!ok && context.mounted) {
              showToast(context, 'Зөвшөөрөгдөөгүй холбоос');
            }
          },
        ),
        SearchBox(
          controller: _search,
          hint: 'Компанийн нэрээр хайх...',
          onChanged: state.setMemberSearch,
        ),
        const SizedBox(height: 10),
        if (companies.isEmpty &&
            (state.loadState('companies').loading ||
                state.loadState('companies').error != null))
          LoadGate(
            load: state.loadState('companies'),
            isEmpty: true,
            empty: const SizedBox.shrink(),
            onRetry: state.loadCompanies,
            children: const [],
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: companies.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Байгууллага олдсонгүй',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF8492A2)),
                    ),
                  )
                : Column(
                    children: [
                      for (final c in companies)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECF2F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  c.name.isEmpty
                                      ? '?'
                                      : c.name.characters.first,
                                  style: const TextStyle(
                                    color: Color(0xFF315277),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.name,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'МАЗХ-ны гишүүн байгууллага',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF8C9AAC),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.check,
                                size: 15,
                                color: Color(0xFF1B9C70),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}

class _DuesMeta extends StatelessWidget {
  final String label;
  final String value;
  const _DuesMeta({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFD7E8F8),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
