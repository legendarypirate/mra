// Бодит backend-тэй (localhost:4100) аппын UI-г бүхэлд нь шалгана.
// Админы алхмыг admin панелийн дууддаг /api/admin endpoint-оор хийнэ.
//
//   flutter test test_e2e/app_e2e_test.dart \
//     --dart-define=E2E_ADMIN_USER=admin --dart-define=E2E_ADMIN_PASS=... \
//     [--dart-define=E2E_API=http://localhost:4100] [--dart-define=E2E_HR=zzb.hr]
//
// HR компанийн туршилтын нууц үг 123456 (npm run seed). Бүртгэл, мэдэгдлийг
// төгсгөлд нь устгаж, татвар болон компанийн төлөвийг анхных руу нь буцаана.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import 'package:mra_new/api.dart';
import 'package:mra_new/main.dart';

const api = String.fromEnvironment(
  'E2E_API',
  defaultValue: 'http://localhost:4100',
);
const adminUser = String.fromEnvironment('E2E_ADMIN_USER');
const adminPass = String.fromEnvironment('E2E_ADMIN_PASS');
const hrUser = String.fromEnvironment('E2E_HR', defaultValue: 'zzb.hr');
const hrPass = String.fromEnvironment('E2E_HR_PASS', defaultValue: '123456');

/// Админы хүсэлтүүд (тестийн бодит сүлжээгээр)
class Admin {
  final http.Client client;
  String token = '';
  Admin(this.client);

  Future<dynamic> call(String method, String path, [Object? body]) async {
    final req = http.Request(method, Uri.parse('$api/api/admin$path'))
      ..headers['Content-Type'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $token';
    if (body != null) req.body = jsonEncode(body);
    final res = await http.Response.fromStream(await client.send(req));
    final data = res.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 300) {
      throw Exception('$method $path → ${res.statusCode} ${res.body}');
    }
    return data;
  }
}

void main() {
  testWidgets(
    'HR: login → sport team → approve → receipt → paid → notice → 401 logout',
    (tester) async {
      HttpOverrides.global = null; // flutter_test-ийн хуурамч HTTP-г унтраана
      // ignore: invalid_use_of_visible_for_testing_member
      FlutterSecureStorage.setMockInitialValues({});
      final net = IOClient(HttpClient());
      // Админд тусдаа client: апп fake-async zone-д, админ бодит zone-д ажиллана
      final adminNet = IOClient(HttpClient());
      final admin = Admin(adminNet);
      final stamp = DateTime.now().millisecondsSinceEpoch % 100000;
      final teamName = 'E2E баг $stamp';
      final noticeTitle = 'E2E мэдэгдэл $stamp';
      int? regId;
      int? noticeId;

      // Бодит IO-г урагшлуулж, UI-г шинэчилнэ
      Future<void> settle([int rounds = 12]) async {
        for (var i = 0; i < rounds; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 120)),
          );
          await tester.pump(const Duration(milliseconds: 120));
        }
      }

      Future<T> real<T>(Future<T> Function() fn) async =>
          (await tester.runAsync(fn)) as T;

      Future<void> tapText(String text, {Finder? within}) async {
        final f = within == null
            ? find.text(text).first
            : find.descendant(of: within, matching: find.text(text)).first;
        if (within == null && find.text(text).evaluate().isEmpty) {
          // Жагсаалтын доод хэсэгт байгаа, хараахан үүсээгүй мөр
          await tester.scrollUntilVisible(
            find.text(text),
            300,
            scrollable: find.byType(Scrollable).first,
          );
        }
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await settle();
      }

      Future<void> pullToRefresh() async {
        final list = find.byType(Scrollable).first;
        // Эхлээд дээш нь гүйлгэнэ: зөвхөн хамгийн дээрээс татахад шинэчилнэ
        await tester.drag(list, const Offset(0, 4000));
        await tester.pumpAndSettle();
        await tester.drag(list, const Offset(0, 500));
        await tester.pump();
        await settle(16);
      }

      // ---- Бэлтгэл: админ, компани, татварын анхны төлөв ----
      final login = await real(
        () => admin.call('POST', '/auth/login', {
          'username': adminUser,
          'password': adminPass,
        }),
      );
      admin.token = login['token'] as String;
      final companies = await real(
        () => admin.call('GET', '/companies?q=$hrUser'),
      );
      final company = (companies['items'] as List).firstWhere(
        (c) => c['username'] == hrUser,
      );
      final companyId = company['id'] as int;
      final companyName = company['name'] as String;
      final season = 2026;
      final originalDue = await real(
        () => admin.call('GET', '/companies/$companyId/dues/$season'),
      );
      // Дахин ажиллуулж болохоор: тухайн оны татварыг төлөөгүй болгоно
      await real(
        () => admin.call('PUT', '/companies/$companyId/dues/$season', {
          'status': 'unpaid',
          'paidDate': '',
          'reference': '',
        }),
      );

      Future<void> cleanup() async {
        await tester.runAsync(() async {
          Future<void> quiet(Future<void> Function() fn) async {
            try {
              await fn();
            } catch (e) {
              debugPrint('cleanup: $e');
            }
          }

          await quiet(
            () => admin.call('PUT', '/companies/$companyId', {'active': true}),
          );
          if (regId != null) {
            await quiet(() => admin.call('DELETE', '/registrations/$regId'));
          }
          if (noticeId != null) {
            await quiet(() => admin.call('DELETE', '/notices/$noticeId'));
          }
          await quiet(
            () => admin.call('PUT', '/companies/$companyId/dues/$season', {
              for (final k in [
                'amount',
                'status',
                'reference',
                'paidDate',
                'dueDate',
              ])
                k: originalDue[k],
            }),
          );
          net.close();
          adminNet.close();
        });
      }

      try {
        await tester.binding.setSurfaceSize(const Size(420, 900));
        await tester.pumpWidget(
          MraApp(
            api: ApiClient(baseUrl: api, client: net),
          ),
        );
        await settle();

        // ---- 1. Зочин: нийтийн мэдээлэл харагдана ----
        expect(find.text('Шууд үйлчилгээ'), findsOneWidget);
        expect(find.text('Авто замчдын спортын арга хэмжээ'), findsWidgets);

        // ---- 2. HR нэвтрэх ----
        await tapText('Миний');
        expect(find.text('Зочин хэрэглэгч'), findsOneWidget);
        await tapText('Нэвтрэх');
        final dialog = find.byType(Dialog);
        expect(dialog, findsOneWidget);
        final fields = find.descendant(
          of: dialog,
          matching: find.byType(TextField),
        );
        await tester.enterText(fields.at(0), hrUser);
        await tester.enterText(fields.at(1), hrPass);
        await tapText('Нэвтрэх', within: dialog);
        await settle();
        expect(find.byType(Dialog), findsNothing);
        expect(find.text(companyName), findsWidgets);
        debugPrint('✓ login as $hrUser ($companyName)');

        // ---- 3. Арга хэмжээ → спорт → сагсан бөмбөгийн баг бүртгүүлэх ----
        await tapText('Event');
        await tapText('Авто замчдын спортын арга хэмжээ');
        await settle();
        expect(find.text('Бүртгүүлэх спорт'), findsOneWidget);
        await tapText('Бүртгүүлэх'); // эхний мөр: сагсан бөмбөг
        final reg = find.byType(Dialog);
        expect(reg, findsOneWidget, reason: 'register dialog did not open');
        final regFields = find.descendant(
          of: reg,
          matching: find.byType(TextField),
        );
        await tester.enterText(regFields.at(0), teamName); // багийн нэр
        await tester.enterText(regFields.at(1), 'Ахлагч Бат'); // ахлагч
        await tester.enterText(regFields.at(2), '99112233'); // утас
        await tester.enterText(regFields.at(3), 'Тоглогч Дорж'); // тоглогч
        await tapText('Бүртгэл илгээх', within: reg);
        await settle();
        expect(find.byType(Dialog), findsNothing, reason: 'register failed');
        expect(
          find.textContaining('баг илгээсэн · Хүлээгдэж буй'),
          findsWidgets,
        );
        await tapText('Миний');
        expect(find.text(teamName), findsOneWidget);
        expect(find.text('Хүлээгдэж буй'), findsWidgets);
        debugPrint('✓ registered "$teamName" (pending)');

        // ---- 4. Админ батлах → апп "Батлагдсан" ----
        final regs = await real(
          () => admin.call(
            'GET',
            '/registrations?companyId=$companyId&status=pending&limit=100',
          ),
        );
        regId =
            (regs['items'] as List).firstWhere(
                  (r) => r['teamName'] == teamName,
                )['id']
                as int;
        await real(
          () => admin.call('POST', '/registrations/$regId/approve', {
            'adminNote': 'E2E баталгаа',
          }),
        );
        await tapText('Миний');
        await pullToRefresh();
        final card = find
            .ancestor(of: find.text(teamName), matching: find.byType(Column))
            .first;
        expect(
          find.descendant(of: card, matching: find.text('Батлагдсан')),
          findsOneWidget,
        );
        expect(find.text('МАЗХ-ын тайлбар: E2E баталгаа'), findsOneWidget);
        debugPrint('✓ admin approved → app shows Батлагдсан');

        // ---- 5. Татварын баримт илгээх ----
        await tapText('Гишүүнчлэл');
        await settle();
        await tapText('$season');
        expect(
          find.text('Төлсөн баримт мэдүүлэх'),
          findsOneWidget,
        ); // төлөөгүй үед л гарна
        await tapText('Төлсөн баримт мэдүүлэх');
        final receipt = find.byType(Dialog);
        final rFields = find.descendant(
          of: receipt,
          matching: find.byType(TextField),
        );
        await tester.enterText(rFields.at(0), 'E2E гүйлгээ $stamp');
        await tester.tap(rFields.at(1)); // огноо сонгогч
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        await tapText('Шалгуулахаар илгээх', within: receipt);
        await settle();
        expect(find.byType(Dialog), findsNothing, reason: 'receipt failed');
        expect(
          find.textContaining('Илгээсэн баримт МАЗХ-д хянагдаж байна'),
          findsOneWidget,
        );
        debugPrint('✓ receipt submitted → Хянаж байна');

        // ---- 6. Админ төлсөн болгох → апп "Баталгаажсан" ----
        final dues = await real(
          () =>
              admin.call('GET', '/dues?year=$season&status=pending&q=$hrUser'),
        );
        final dueId = (dues['items'] as List).single['id'] as int;
        await real(
          () => admin.call('POST', '/dues/$dueId/approve', {'amount': 2500000}),
        );
        await pullToRefresh();
        expect(find.text('✓ Төлбөр баталгаажсан.'), findsOneWidget);
        debugPrint('✓ admin marked paid → Баталгаажсан');

        // ---- 7. Админ гишүүдэд мэдэгдэл → апп харуулна, зочинд харагдахгүй ----
        final notice = await real(
          () => admin.call('POST', '/notices', {
            'title': noticeTitle,
            'body': 'E2E туршилтын мэдэгдэл',
            'audience': 'members',
            'published': true,
          }),
        );
        noticeId = notice['id'] as int;
        await tapText('Мэдээ');
        await pullToRefresh();
        expect(find.text(noticeTitle), findsOneWidget);
        debugPrint('✓ admin posted members notice → app shows it');

        await tapText('Миний');
        await tapText('Системээс гарах');
        expect(find.text('Зочин хэрэглэгч'), findsOneWidget);
        await tapText('Мэдээ');
        await pullToRefresh();
        expect(find.text(noticeTitle), findsNothing);
        debugPrint('✓ after logout the members notice is hidden');

        // ---- 8. Эрх хүчингүй болбол (401) автоматаар гарна ----
        await tapText('Миний');
        await tapText('Нэвтрэх');
        final again = find.byType(Dialog);
        final f2 = find.descendant(of: again, matching: find.byType(TextField));
        await tester.enterText(f2.at(0), hrUser);
        await tester.enterText(f2.at(1), hrPass);
        await tapText('Нэвтрэх', within: again);
        await settle();
        expect(find.text(companyName), findsWidgets);
        await real(
          () => admin.call('PUT', '/companies/$companyId', {'active': false}),
        );
        await pullToRefresh();
        expect(find.text('Зочин хэрэглэгч'), findsOneWidget);
        expect(
          find.text('Нэвтрэх хугацаа дууссан. HR эрхээр дахин нэвтэрнэ үү.'),
          findsOneWidget,
        );
        debugPrint('✓ token rejected (401) → app logged out by itself');
      } finally {
        await cleanup();
      }
    },
    skip: adminUser.isEmpty || adminPass.isEmpty,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
