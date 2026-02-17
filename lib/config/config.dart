// class ApiConfig {
//   static const String baseUrl =
//       // 'http://localhost:8093/api/v1/';

//       // 'http://qrorder.ddns.net:8098/api/v1/';
//       // 'http://192.168.5.250:8098/api/v1/';
//       // 'https://api-demo-crm.thanvasupos.com/api/';
//       // 'http://localhost:8102/api/v1/';
//       'https://api-thanvasucafe-qrorder.thanvasupos.com/api/v1/';
//   // 'https://dev-api.thanvasupos.com/api/v1/';
//   // 'http://saladconcept.theworkpc.com:8098/api/v1/';

//   static Uri getFullUrl(String endpoint) {
//     return Uri.parse(baseUrl).resolveUri(Uri.parse(endpoint));
//   }
// }
import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:app_staff_order_khaothong_hill/services/config_service.dart';
import 'package:app_staff_order_khaothong_hill/services/member_service.dart';
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:app_staff_order_khaothong_hill/services/payment_service.dart';
import 'package:app_staff_order_khaothong_hill/services/rest_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ApiConfig {
  static final RxString _baseUrlRx = RxString(DEFAULT_BASE_URL);

  static const String DEFAULT_BASE_URL =
      // "http://10.10.0.250:8103/api/v1/";
      'https://api-thanvasucafe-qrorder.thanvasupos.com/api/v1/';

  static String get baseUrl {
    final storage = GetStorage();
    final storedUrl = storage.read<String>('baseUrl') ?? DEFAULT_BASE_URL;
    if (_baseUrlRx.value != storedUrl) {
      _baseUrlRx.value = storedUrl;
    }
    return storedUrl;
  }

  static set baseUrl(String url) {
    final storage = GetStorage();
    storage.write('baseUrl', url);
    _baseUrlRx.value = url;
    refreshServices();
  }

  static Uri getFullUrl(String endpoint) {
    return Uri.parse(baseUrl).resolveUri(Uri.parse(endpoint));
  }

  static void resetToDefault() {
    baseUrl = DEFAULT_BASE_URL;
  }

  static Stream<String> get baseUrlStream => _baseUrlRx.stream;

  static void refreshServices() {
    if (Get.isRegistered<BaseService>()) {
      Get.find<BaseService>().reinitialize();
    }

    if (Get.isRegistered<RestService>()) {
      Get.find<RestService>().reinitialize();
    }

    if (Get.isRegistered<ConfigService>()) {
      Get.find<ConfigService>().reinitialize();
    }

    if (Get.isRegistered<OrderService>()) {
      Get.find<OrderService>().reinitialize();
    }

    if (Get.isRegistered<PaymentService>()) {
      Get.find<PaymentService>().reinitialize();
    }

    if (Get.isRegistered<MemberService>()) {
      Get.find<MemberService>().reinitialize();
    }

    if (Get.isRegistered<ConfigController>()) {
      Get.find<ConfigController>().fetchConfig();
    }
  }
}
