import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/services/config_service.dart';

class ConfigController extends GetxController {
  final ConfigService _configService = Get.find<ConfigService>();
  final RxMap<String, dynamic> config = RxMap<String, dynamic>();

  @override
  void onInit() {
    super.onInit();
    print('ConfigController onInit called');
    fetchConfig();
  }

  Future<void> fetchConfig() async {
    try {
      final response = await _configService.getConfig(1);
      if (response.isOk) {
        config.value = response.body;
      } else {
        print('Failed to fetch config: ${response.statusText}');
      }
    } catch (e) {
      print('Error fetching config: $e');
    }
  }

  dynamic getConfigValue(String key) {
    return config[key];
  }
}
