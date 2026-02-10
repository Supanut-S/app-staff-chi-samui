import 'package:ThanvasuCafe_StaffOrder/controllers/counter_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/order_table_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/services/config_service.dart';
import 'package:ThanvasuCafe_StaffOrder/services/member_service.dart';
import 'package:ThanvasuCafe_StaffOrder/services/order_service.dart';
import 'package:ThanvasuCafe_StaffOrder/services/payment_service.dart';
import 'package:ThanvasuCafe_StaffOrder/services/rest_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/config/app_translations.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/cart_order_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/notification_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/routes/app_routes.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';
import 'controllers/language_controller.dart';
import 'firebase_options.dart';
import 'views/pages/login/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final languageController = Get.put(LanguageController());

  Get.put(CartController());
  Get.put(CounterController(0));
  Get.put(NotificationController());
  Get.put(PaymentService());
  Get.put(OrderService());
  Get.put(ConfigService());
  Get.put(RestService());
  Get.put(MemberService());
  Get.put(OrdertableDetailController());

  var appTranslations = AppTranslations();
  await appTranslations.loadTranslations();

  runApp(MyApp(
    appTranslations: appTranslations,
    languageController: languageController,
  ));
}

class MyApp extends StatelessWidget {
  final AppTranslations appTranslations;
  final LanguageController languageController;

  const MyApp({
    Key? key,
    required this.appTranslations,
    required this.languageController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          translations: appTranslations,
          getPages: AppRoutes.routes,
          locale: languageController.currentLocale.value,
          fallbackLocale: const Locale('th', 'TH'),
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.transparent,
              background: ThanvasuCafe_StaffOrderColors.light.shade50,
            ),
            useMaterial3: true,
            fontFamily:
                languageController.isThaiLanguage() ? 'Sukhumvit' : 'Sukhumvit',
          ),
          home: const LoginPage(),
        ));
  }
}
