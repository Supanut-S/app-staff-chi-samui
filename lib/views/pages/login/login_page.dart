import 'dart:ui';

import 'package:ThanvasuCafe_StaffOrder/controllers/login_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/language_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/menu_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/views/themes/styles/app_theme.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/popups/api_url_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controller = Get.put(LoginController());
  final LanguageController languageController = Get.find<LanguageController>();
  String appVersion = '';

  @override
  void initState() {
    super.initState();
    _getAppVersion();
  }

  Future<void> _getAppVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        appVersion = 'v${packageInfo.version}';
      });
      print('App version loaded: $appVersion');
    } catch (e) {
      print('Error loading app version: $e');
    }
  }

  void _changeLanguage(String langCode, String countryCode) {
    var locale = Locale(langCode, countryCode);
    Get.updateLocale(locale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThanvasuCafe_StaffOrderColors.light.shade50,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(0, 40, 0, 0),
                      child: Container(
                        width: 200.0,
                        height: 200.0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        alignment: const AlignmentDirectional(0.0, 0.0),
                        child: Image.asset('assets/images/thanvasu_logo.png'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.settings_ethernet, size: 16),
                        label: Text('config_url'.tr),
                        onPressed: () {
                          Get.dialog(
                            ApiUrlDialog(),
                            barrierDismissible: true,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blueGrey,
                          side: const BorderSide(color: Colors.blueGrey),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 570.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 4.0,
                            color: Colors.grey,
                            offset: Offset(0.0, 2.0),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'welcome'.tr,
                              textAlign: TextAlign.center,
                              style: AppTheme.displayMedium,
                            ),
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                  0.0, 12.0, 0.0, 24.0),
                              child: Text(
                                'info_text'.tr,
                                textAlign: TextAlign.center,
                                style: AppTheme.displaySmall,
                              ),
                            ),
                            Container(
                              height: 50.0,
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: TextField(
                                onChanged: (value) =>
                                    controller.emailAddress.value = value,
                                decoration: InputDecoration(
                                  hintText: 'username'.tr,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  fillColor: Colors.transparent,
                                  filled: true,
                                  hintStyle: const TextStyle(fontSize: 12.0),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 50.0,
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Obx(() => TextField(
                                    onChanged: (value) =>
                                        controller.password.value = value,
                                    obscureText:
                                        !controller.passwordVisibility.value,
                                    decoration: InputDecoration(
                                      hintText: 'password'.tr,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      fillColor: Colors.transparent,
                                      filled: true,
                                      hintStyle:
                                          const TextStyle(fontSize: 12.0),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                            controller.passwordVisibility.value
                                                ? Icons.visibility
                                                : Icons.visibility_off),
                                        color: Colors.grey,
                                        onPressed: () => controller
                                            .passwordVisibility
                                            .toggle(),
                                      ),
                                    ),
                                  )),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                child: Text(
                                  'login'.tr,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ThanvasuCafe_StaffOrderColors
                                      .blue.shade50,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () async {
                                  bool success = await controller.login();
                                  if (success) {
                                    Get.dialog(
                                      const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      barrierDismissible: false,
                                    );
                                    Get.put(MenuItemController());
                                    await Get.find<MenuItemController>()
                                        .checkAndNavigateAfterLogin();
                                  } else {
                                    print('fail');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      appVersion.isNotEmpty ? appVersion : '',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 50,
            right: 16,
            child: Obx(() => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: PopupMenuButton<String>(
                    icon: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.language,
                              color: ThanvasuCafe_StaffOrderColors.blue.shade50,
                              size: 20),
                          const SizedBox(width: 6),
                          Text(
                            languageController.isThaiLanguage() ? 'TH' : 'EN',
                            style: TextStyle(
                              color: ThanvasuCafe_StaffOrderColors.blue.shade50,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_drop_down,
                              color: ThanvasuCafe_StaffOrderColors.blue.shade50,
                              size: 18),
                        ],
                      ),
                    ),
                    offset: const Offset(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (String value) {
                      languageController.changeLanguage(value);
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'th_TH',
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const Text('🇹🇭',
                                  style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 12),
                              Text(
                                'ไทย',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      languageController.isThaiLanguage()
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                ),
                              ),
                              const Spacer(),
                              if (languageController.isThaiLanguage())
                                const Icon(Icons.check,
                                    color: Colors.green, size: 20),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'en_US',
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const Text('🇺🇸',
                                  style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 12),
                              Text(
                                'English',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      languageController.isEnglishLanguage()
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                ),
                              ),
                              const Spacer(),
                              if (languageController.isEnglishLanguage())
                                const Icon(Icons.check,
                                    color: Colors.green, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ],
      ),
    );
  }
}
