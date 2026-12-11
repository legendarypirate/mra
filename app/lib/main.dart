import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'api.dart';
import 'app_state.dart';
import 'screens/shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MraApp());
}

class MraApp extends StatefulWidget {
  /// Тестэд хуурамч сервертэй client өгнө
  final ApiClient? api;
  const MraApp({super.key, this.api});

  @override
  State<MraApp> createState() => _MraAppState();
}

class _MraAppState extends State<MraApp> {
  late final Future<AppState> _future = AppState.load(api: widget.api);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMraTheme(),
            home: const Scaffold(
              backgroundColor: MraColors.surface,
              body: Center(
                child: CircularProgressIndicator(color: MraColors.gold),
              ),
            ),
          );
        }
        return AppScope(
          notifier: snapshot.data!,
          child: MaterialApp(
            title: 'MRA Connect',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: messengerKey,
            // Вэб дээр хулганаар татаж шинэчлэх (pull-to-refresh)
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            ),
            theme: buildMraTheme(),
            home: const AppShell(),
          ),
        );
      },
    );
  }
}
