import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mra_new/api.dart';
import 'package:mra_new/main.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('home shows events and notices from the API', (tester) async {
    final client = MockClient((req) async {
      switch (req.url.path) {
        case '/api/app/events':
          return _json({
            'items': [
              {
                'id': 7,
                'title': 'Туршилтын арга хэмжээ',
                'category': 'training',
                'status': 'open',
                'date': '2026.12.20',
              },
            ],
          });
        case '/api/app/notices':
          return _json({
            'items': [
              {'id': 3, 'title': 'Шинэ зар', 'body': 'Зарын агуулга'},
            ],
          });
      }
      return _json({'message': 'Ийм хаяг олдсонгүй.'}, 404);
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      MraApp(
        api: ApiClient(baseUrl: 'http://test', client: client),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Нүүр'), findsWidgets);
    expect(find.text('Шууд үйлчилгээ'), findsOneWidget);
    expect(find.text('Туршилтын арга хэмжээ'), findsWidgets);
    await tester.tap(find.text('Мэдээ'));
    await tester.pumpAndSettle();
    expect(find.text('Шинэ зар'), findsOneWidget);
  });

  testWidgets('shows an error with retry when the server is down', (
    tester,
  ) async {
    final client = MockClient((req) async => throw Exception('offline'));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      MraApp(
        api: ApiClient(baseUrl: 'http://test', client: client),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Сервертэй холбогдож чадсангүй'), findsWidgets);
    expect(find.text('Дахин оролдох'), findsWidgets);
  });

  test('a 401 on an authenticated call clears the token', () async {
    var loggedOut = false;
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient(
        (req) async => _json({'message': 'HR эрхээр нэвтэрнэ үү.'}, 401),
      ),
    )..onUnauthorized = () => loggedOut = true;
    await api.setToken('old-token');
    await expectLater(api.get('/me'), throwsA(isA<ApiException>()));
    expect(loggedOut, isTrue);
    expect(api.hasToken, isFalse);
  });

  test(
    'retries once when a kept-alive connection was already closed',
    () async {
      var calls = 0;
      final api = ApiClient(
        baseUrl: 'http://test',
        client: MockClient((req) async {
          calls++;
          if (calls == 1) {
            throw http.ClientException('Connection closed before full header');
          }
          return _json({'items': []});
        }),
      );
      expect(await api.get('/events'), {'items': []});
      expect(calls, 2);
    },
  );
}
