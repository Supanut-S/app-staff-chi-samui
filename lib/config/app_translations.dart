import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AppTranslations extends Translations {
  Map<String, dynamic> translations = {};

  @override
  Map<String, Map<String, String>> get keys {
    return translations.map((key, value) {
      return MapEntry(key, Map<String, String>.from(value));
    });
  }

  Future<void> loadTranslations() async {
    translations['th_TH'] =
        json.decode(await rootBundle.loadString('assets/locales/th_TH.json'));
    translations['en_US'] =
        json.decode(await rootBundle.loadString('assets/locales/en_US.json'));
  }
}
