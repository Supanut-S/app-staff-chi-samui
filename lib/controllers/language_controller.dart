import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LanguageController extends GetxController {
  final storage = GetStorage();

  var currentLanguage = 'en_US'.obs;
  var currentLocale = const Locale('en', 'US').obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedLanguage();
  }

  void loadSavedLanguage() {
    String? savedLanguage = storage.read('language');
    if (savedLanguage != null) {
      currentLanguage.value = savedLanguage;
      switch (savedLanguage) {
        case 'th_TH':
          currentLocale.value = const Locale('th', 'TH');
          break;
        case 'en_US':
          currentLocale.value = const Locale('en', 'US');
          break;
        default:
          currentLocale.value = const Locale('th', 'TH');
      }
      Get.updateLocale(currentLocale.value);
    }
  }

  void changeLanguage(String languageCode) {
    Locale newLocale;

    switch (languageCode) {
      case 'th_TH':
        newLocale = const Locale('th', 'TH');
        break;
      case 'en_US':
        newLocale = const Locale('en', 'US');
        break;
      default:
        newLocale = const Locale('th', 'TH');
        languageCode = 'th_TH';
    }

    currentLanguage.value = languageCode;
    currentLocale.value = newLocale;

    storage.write('language', languageCode);

    Get.updateLocale(newLocale);
  }

  void toggleLanguage() {
    if (currentLanguage.value == 'th_TH') {
      changeLanguage('en_US');
    } else {
      changeLanguage('th_TH');
    }
  }

  String getCurrentLanguageName() {
    switch (currentLanguage.value) {
      case 'th_TH':
        return 'ไทย';
      case 'en_US':
        return 'English';
      default:
        return 'ไทย';
    }
  }

  String getCurrentLanguageCode() {
    return currentLanguage.value;
  }

  bool isThaiLanguage() {
    return currentLanguage.value == 'th_TH';
  }

  bool isEnglishLanguage() {
    return currentLanguage.value == 'en_US';
  }
}
