import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const MaterialColor gold = MaterialColor(
    _goldPrimaryValue,
    <int, Color>{
      50: Color(0xFFFFFDF8),
      100: Color(0xFFFCF7EE),
      200: Color(0xFFF8EEDB),
      300: Color(0xFFF2DFB7),
      400: Color(0xFFF0CD8F),
      500: Color(0xFFEBBD67),
      600: Color(_goldPrimaryValue),
      700: Color(0xFFB88A30),
      800: Color(0xFF8A6724),
    },
  );
  static const int _goldPrimaryValue = 0xFFDDAD51;

  static const MaterialColor blue = MaterialColor(
    _bluePrimaryValue,
    <int, Color>{
      50: Color(_bluePrimaryValue),
      100: Color(0xFF191970),
    },
  );
  static const int _bluePrimaryValue = 0xFF4839EF;

  static const MaterialColor light = MaterialColor(
    _lightPrimaryValue,
    <int, Color>{
      50: Color(_lightPrimaryValue),
    },
  );
  static const int _lightPrimaryValue = 0xFFFFF0E4;

  static const MaterialColor darkRed = MaterialColor(
    _darkRedPrimaryValue,
    <int, Color>{
      50: Color(_darkRedPrimaryValue),
      100: Color(0xFF5A0B0B),
    },
  );
  static const int _darkRedPrimaryValue = 0xFFAF1B1B;

  static const MaterialColor darkblue = MaterialColor(
    _darkbluePrimaryValue,
    <int, Color>{
      50: Color(_darkbluePrimaryValue),
      100: Color(0xFF57636C),
    },
  );
  static const int _darkbluePrimaryValue = 0x411D2429;

  static const MaterialColor orange = MaterialColor(
    _orangePrimaryValue,
    <int, Color>{50: Color(0xFFFF8325), 100: Color(_orangePrimaryValue)},
  );
  static const int _orangePrimaryValue = 0xFFFFB242;

  static const MaterialColor green =
      MaterialColor(_greenPrimaryValue, <int, Color>{
    50: Color(_greenPrimaryValue),
  });
  static const int _greenPrimaryValue = 0xFF88d049;

  static const Color peach = Color(0xffeca881);
  static const Color navi = Color(0xff1e4169);
}
