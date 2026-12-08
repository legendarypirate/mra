import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mra_new/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MRA home shows tabs', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const MraApp());
    await tester.pumpAndSettle();
    expect(find.text('Нүүр'), findsWidgets);
    expect(find.text('Шууд үйлчилгээ'), findsOneWidget);
  });
}
