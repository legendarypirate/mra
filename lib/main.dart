import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MraApp());
}

class MraApp extends StatefulWidget {
  const MraApp({super.key});

  @override
  State<MraApp> createState() => _MraAppState();
}

class _MraAppState extends State<MraApp> {
  late final Future<AppState> _future = AppState.load();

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
            theme: buildMraTheme(),
            home: const AppShell(),
          ),
        );
      },
    );
  }
}
