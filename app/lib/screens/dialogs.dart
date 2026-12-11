import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/ui.dart';

Future<void> showLoginDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xA8061326),
    builder: (_) => const _LoginDialog(),
  );
}

Future<void> showRegisterDialog(
  BuildContext context, {
  required int eventId,
  Registration? registration,
  String? sportKind,
}) async {
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xA8061326),
    builder: (_) => _RegisterDialog(
      eventId: eventId,
      registration: registration,
      sportKind: sportKind,
    ),
  );
}

Future<void> showReceiptDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xA8061326),
    builder: (_) => const _ReceiptDialog(),
  );
}

Future<void> showContactDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Холбоо барих'),
      content: const Text(
        'Монголын авто замчдын холбоо\nУтас: +976 70113288\nИ-мэйл: info@mra.mn\nВеб: https://mra.mn/',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Хаах'),
        ),
      ],
    ),
  );
}

class _DialogShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  const _DialogShell({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
          maxWidth: 460,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(23, 23, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Color(0xFF8693A3),
                            fontSize: 11,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF2F5F9),
                      foregroundColor: const Color(0xFF475D79),
                      minimumSize: const Size(31, 31),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(23, 17, 23, 23),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginDialog extends StatefulWidget {
  const _LoginDialog();

  @override
  State<_LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<_LoginDialog> {
  final user = TextEditingController();
  final pass = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _DialogShell(
      title: 'Компанийн HR нэвтрэлт',
      subtitle: 'МАЗХ-аас олгосон байгууллагын HR эрхээр нэвтэрнэ.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Нэвтрэх нэр'),
          TextField(controller: user, decoration: mraInput('Компанийн HR нэр')),
          const SizedBox(height: 13),
          const FieldLabel('Нууц код'),
          TextField(
            controller: pass,
            obscureText: true,
            decoration: mraInput('Нууц үг'),
          ),
          const SizedBox(height: 16),
          GoldButton(
            label: 'Нэвтрэх',
            icon: Icons.lock_outline,
            busy: busy,
            onPressed: () async {
              if (user.text.trim().isEmpty || pass.text.isEmpty) {
                showToast(context, 'Нэвтрэх нэр, нууц кодоо оруулна уу.');
                return;
              }
              final state = AppScope.of(context);
              setState(() => busy = true);
              final error = await state.login(user.text, pass.text);
              if (!context.mounted) return;
              setState(() => busy = false);
              if (error != null) {
                showToast(context, error);
                return;
              }
              final pending = state.pendingEvent;
              final sport = state.pendingSport;
              state.pendingEvent = null;
              state.pendingSport = null;
              if (context.mounted) Navigator.pop(context);
              if (!context.mounted) return;
              showToast(context, 'HR эрхээр нэвтэрлээ');
              if (pending != null) {
                final reason = state.registerBlockReason(pending, sport);
                if (reason == null) {
                  await showRegisterDialog(
                    context,
                    eventId: pending,
                    sportKind: sport,
                  );
                } else if (reason == 'dues') {
                  showToast(
                    context,
                    'Энэ арга хэмжээнд ${state.seasonYear} оны татвар баталгаажсан байх ёстой.',
                  );
                  state.showTab('members');
                } else {
                  showToast(context, reason);
                }
              } else {
                state.showTab('profile');
              }
            },
          ),
          // Туршилтын эрх зөвхөн хөгжүүлэлтийн (debug) хувилбарт харагдана
          if (kDebugMode) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5FB),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Демо турших эрхүүд',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF536B87),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF536B87),
                        height: 1.6,
                      ),
                      children: [
                        TextSpan(text: 'HR: '),
                        TextSpan(
                          text: 'ulemjiin.hr',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(text: ' / '),
                        TextSpan(
                          text: '123456',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: () {
                      user.text = 'ulemjiin.hr';
                      pass.text = '123456';
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFDCE5F1)),
                      foregroundColor: const Color(0xFF34567B),
                    ),
                    child: const Text(
                      'HR мэдээлэл бөглөх',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAE8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFFEBBE)),
              ),
              child: const Text(
                'Эдгээр нь зөвхөн тестийн нэвтрэх нэр, код. Бодит МАЗХ эрх биш.',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFA26C1E),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RegisterDialog extends StatefulWidget {
  final int eventId;
  final Registration? registration;
  final String? sportKind;
  const _RegisterDialog({
    required this.eventId,
    this.registration,
    this.sportKind,
  });

  @override
  State<_RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<_RegisterDialog> {
  late final TextEditingController team;
  late final TextEditingController captain;
  late final TextEditingController phone;
  late final TextEditingController note;
  late String gender;
  late List<Player> players;
  bool _genderReady = false;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    final r = widget.registration;
    team = TextEditingController(text: r?.teamName ?? '');
    captain = TextEditingController(text: r?.captain ?? '');
    phone = TextEditingController(text: r?.phone ?? '');
    note = TextEditingController(text: r?.note ?? '');
    players = r?.players.map((p) => p.copy()).toList() ?? [Player()];
    gender = r?.gender ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_genderReady) return;
    final event = AppScope.of(context).eventById(widget.eventId);
    if (gender.isEmpty) {
      gender = event?.category == 'sport' ? 'Эрэгтэй' : 'Оролцогч';
    }
    _genderReady = true;
  }

  @override
  void dispose() {
    team.dispose();
    captain.dispose();
    phone.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final event = state.eventById(widget.eventId);
    if (event == null) return const SizedBox.shrink();
    final sport = event.category == 'sport';
    final sportId = widget.registration?.sportKind ?? widget.sportKind;
    final sportLabel = event.isSports
        ? (sportById(sportId)?.name ?? 'Спорт')
        : event.title;
    final genderOptions = sport
        ? const ['Эрэгтэй', 'Эмэгтэй', 'Холимог']
        : const ['Оролцогч', 'Сонирхол'];

    return _DialogShell(
      title: widget.registration != null
          ? 'Бүртгэл засах'
          : (sport ? 'Баг бүртгүүлэх' : 'Төлөөлөгч бүртгүүлэх'),
      subtitle: '$sportLabel · ${state.seasonYear}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3FA),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF63758B),
                  height: 1.55,
                ),
                children: [
                  const TextSpan(text: 'Байгууллага: '),
                  TextSpan(
                    text: state.currentCompany()?.name ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: event.demo ? '. Энэ нь албан бус демо бүртгэл.' : '.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 13),
          FieldLabel(sport ? 'Багийн нэр' : 'Төлөөллийн нэр'),
          TextField(
            controller: team,
            decoration: mraInput(
              sport
                  ? 'Жишээ: Үлэмжийн зам — баг А'
                  : 'Жишээ: Мэргэжлийн төлөөлөл',
            ),
          ),
          const SizedBox(height: 13),
          FieldLabel(sport ? 'Ангилал' : 'Бүртгэлийн төрөл'),
          DropdownButtonFormField<String>(
            initialValue: genderOptions.contains(gender)
                ? gender
                : genderOptions.first,
            items: [
              for (final g in genderOptions)
                DropdownMenuItem(
                  value: g,
                  child: Text(g == 'Сонирхол' ? 'Оролцох сонирхол' : g),
                ),
            ],
            onChanged: (v) => setState(() => gender = v ?? gender),
            decoration: mraInput(null),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(sport ? 'Багийн ахлагч' : 'Хариуцсан ажилтан'),
                    TextField(controller: captain, decoration: mraInput('Нэр')),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Холбоо барих утас'),
                    TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: mraInput('99XXXXXX'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  sport ? 'Тоглогчдын нэрс' : 'Оролцох хүмүүс',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SoftButton(
                label: 'Нэмэх',
                icon: Icons.add,
                onPressed: () => setState(() => players.add(Player())),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              sport
                  ? 'Нэрсийг дараа нь засах боломжтой. Жинхэнэ тэмцээний бүрэлдэхүүний тоог журам батлагдсаны дараа шалгана.'
                  : 'Нэрсийг дараа нь засах боломжтой.',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF77869B),
                height: 1.65,
              ),
            ),
          ),
          for (var i = 0; i < players.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      initialValue: players[i].name,
                      onChanged: (v) => players[i].name = v,
                      decoration: mraInput(
                        sport ? 'Тоглогчийн нэр' : 'Оролцогчийн нэр',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      initialValue: players[i].sub,
                      onChanged: (v) => players[i].sub = v,
                      decoration: mraInput(
                        sport ? 'Дугаар / үүрэг' : 'Албан тушаал',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 30,
                    height: 39,
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          if (players.length > 1) {
                            players.removeAt(i);
                          } else {
                            players[i] = Player();
                          }
                        });
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFFFF0F1),
                        foregroundColor: const Color(0xFFB94F59),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: const Text('×'),
                    ),
                  ),
                ],
              ),
            ),
          const FieldLabel('Нэмэлт тайлбар'),
          TextField(controller: note, maxLines: 3, decoration: mraInput(null)),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFAE8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFFEBBE)),
            ),
            child: const Text(
              'Бүртгэл «Хүлээгдэж буй» төлөвтэй илгээгдэж, МАЗХ админ батална.',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFFA26C1E),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          GoldButton(
            label: widget.registration != null
                ? 'Өөрчлөлт хадгалах'
                : 'Бүртгэл илгээх',
            icon: Icons.send_outlined,
            busy: busy,
            onPressed: () async {
              final named = players
                  .where((p) => p.name.trim().isNotEmpty)
                  .toList();
              if (named.isEmpty) {
                showToast(context, 'Дор хаяж нэг хүний нэр оруулна уу.');
                return;
              }
              setState(() => busy = true);
              final error = await state.saveRegistration(
                eventId: widget.eventId,
                existing: widget.registration,
                sportKind: sportId,
                teamName: team.text,
                gender: gender,
                captain: captain.text,
                phone: phone.text,
                note: note.text,
                players: named,
              );
              if (!context.mounted) return;
              setState(() => busy = false);
              if (error != null) {
                showToast(context, error);
                return;
              }
              Navigator.pop(context);
              showToast(context, 'Бүртгэл илгээгдлээ — админ батална');
            },
          ),
        ],
      ),
    );
  }
}

class _ReceiptDialog extends StatefulWidget {
  const _ReceiptDialog();

  @override
  State<_ReceiptDialog> createState() => _ReceiptDialogState();
}

class _ReceiptDialogState extends State<_ReceiptDialog> {
  final reference = TextEditingController();
  final paidDate = TextEditingController();
  bool _seeded = false;
  bool busy = false;
  late int year;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    final state = AppScope.of(context);
    year = state.memberYear;
    final dues = state.fee(year);
    if (dues.reference.isNotEmpty) reference.text = dues.reference;
    _seeded = true;
  }

  @override
  void dispose() {
    reference.dispose();
    paidDate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final dues = state.fee(year);
    return _DialogShell(
      title: 'Төлбөр мэдүүлэх',
      subtitle: '$year оны гишүүний татвар',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3FA),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              '${state.currentCompany()?.name} · ${money(dues.amount)}. Энэ нь банкны төлбөр хийдэггүй. Төлсөн баримтын мэдээллийг МАЗХ шалгаж баталгаажуулна.',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF63758B),
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 13),
          const FieldLabel('Гүйлгээний утга / баримтын дугаар'),
          TextField(
            controller: reference,
            decoration: mraInput('Гүйлгээний дугаар'),
          ),
          const SizedBox(height: 13),
          const FieldLabel('Төлсөн огноо'),
          TextField(
            controller: paidDate,
            readOnly: true,
            decoration: mraInput('2026-11-04'),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null) {
                paidDate.text =
                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
              }
            },
          ),
          const SizedBox(height: 16),
          GoldButton(
            label: 'Шалгуулахаар илгээх',
            icon: Icons.send_outlined,
            busy: busy,
            onPressed: () async {
              if (reference.text.trim().isEmpty || paidDate.text.isEmpty) {
                showToast(
                  context,
                  'Баримтын дугаар болон огноогоо оруулна уу.',
                );
                return;
              }
              setState(() => busy = true);
              final error = await state.submitReceipt(
                year: year,
                reference: reference.text,
                paidDate: paidDate.text,
              );
              if (!context.mounted) return;
              setState(() => busy = false);
              if (error != null) {
                showToast(context, error);
                return;
              }
              Navigator.pop(context);
              showToast(context, 'Баримтын мэдээлэл илгээгдлээ');
            },
          ),
        ],
      ),
    );
  }
}
