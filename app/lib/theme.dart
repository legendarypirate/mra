import 'package:flutter/material.dart';

class MraColors {
  static const navy = Color(0xFF122747);
  static const deep = Color(0xFF0A1D35);
  static const gold = Color(0xFFF9B63B);
  static const gold2 = Color(0xFFFDDC91);
  static const ink = Color(0xFF15263E);
  static const slate = Color(0xFF63748C);
  static const line = Color(0xFFE6EBF2);
  static const surface = Color(0xFFF5F7FB);
  static const green = Color(0xFF1B9C70);
  static const red = Color(0xFFDB5260);
  static const blue = Color(0xFF416DE6);
}

class PillStyle {
  final Color color;
  final Color background;
  const PillStyle(this.color, this.background);

  static const green = PillStyle(Color(0xFF12815E), Color(0xFFE2F6EF));
  static const amber = PillStyle(Color(0xFF9B6B21), Color(0xFFFFF1D7));
  static const gray = PillStyle(Color(0xFF647387), Color(0xFFEEF1F5));
  static const blue = PillStyle(Color(0xFF4165A0), Color(0xFFEAF0FD));
  static const red = PillStyle(Color(0xFFC04E59), Color(0xFFFFEDF0));

  static PillStyle forBadge(String key) {
    switch (key) {
      case 'green':
        return green;
      case 'amber':
        return amber;
      case 'blue':
        return blue;
      case 'red':
        return red;
      default:
        return gray;
    }
  }
}

LinearGradient themeGradient(String theme) {
  switch (theme) {
    case 'sport':
      return const LinearGradient(
        begin: Alignment(-0.8, -1),
        end: Alignment(0.9, 1),
        colors: [Color(0xFF0E2745), Color(0xFF17466B), Color(0xFF31707C)],
        stops: [0, 0.59, 1],
      );
    case 'expo':
      return const LinearGradient(
        begin: Alignment(-0.8, -1),
        end: Alignment(0.9, 1),
        colors: [Color(0xFF112844), Color(0xFF2D4C66), Color(0xFF415E71)],
        stops: [0, 0.64, 1],
      );
    case 'road':
      return const LinearGradient(
        begin: Alignment(-0.8, -1),
        end: Alignment(0.9, 1),
        colors: [Color(0xFF23334D), Color(0xFF3E5473), Color(0xFF5B7880)],
        stops: [0, 0.67, 1],
      );
    case 'study':
      return const LinearGradient(
        begin: Alignment(-0.8, -1),
        end: Alignment(0.9, 1),
        colors: [Color(0xFF15364B), Color(0xFF23646B), Color(0xFF387B80)],
        stops: [0, 0.67, 1],
      );
    case 'ball':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF112642), Color(0xFF21547A), Color(0xFF376887)],
        stops: [0, 0.65, 1],
      );
    case 'volley':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1A3965), Color(0xFF3C6CA8)],
      );
    default:
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF102945), Color(0xFF285887)],
      );
  }
}

LinearGradient eventArtGradient(String theme) {
  switch (theme) {
    case 'sport':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF132A4A), Color(0xFF356EA0)],
      );
    case 'ball':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0F3654), Color(0xFF2C7097)],
      );
    case 'volley':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF30538B), Color(0xFF7DA9CF)],
      );
    case 'expo':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF405162), Color(0xFF9AA5B1)],
      );
    case 'study':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF367F89), Color(0xFF91BDAD)],
      );
    case 'road':
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF45465B), Color(0xFFA3937F)],
      );
    default:
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF183451), Color(0xFF4C7DA5)],
      );
  }
}

ThemeData buildMraTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: MraColors.navy,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: MraColors.surface,
    fontFamily: null,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: MraColors.ink,
      displayColor: MraColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: MraColors.ink,
      elevation: 0,
    ),
  );
}
