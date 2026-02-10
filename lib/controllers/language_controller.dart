import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LanguageController extends GetxController {
  final storage = GetStorage();

  var currentLanguage = 'th_TH'.obs;
  var currentLocale = Locale('th', 'TH').obs;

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
          currentLocale.value = Locale('th', 'TH');
          break;
        case 'en_US':
          currentLocale.value = Locale('en', 'US');
          break;
        default:
          currentLocale.value = Locale('th', 'TH');
      }
      Get.updateLocale(currentLocale.value);
    }
  }

  void changeLanguage(String languageCode) {
    Locale newLocale;

    switch (languageCode) {
      case 'th_TH':
        newLocale = Locale('th', 'TH');
        break;
      case 'en_US':
        newLocale = Locale('en', 'US');
        break;
      default:
        newLocale = Locale('th', 'TH');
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
