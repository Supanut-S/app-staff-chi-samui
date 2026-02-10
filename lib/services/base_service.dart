// import 'package:app_staff_order_khaothong_hill/config/config.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';

// class BaseService extends GetConnect {
//   @override
//   void onInit() {
//     super.onInit();
//     httpClient.baseUrl = ApiConfig.baseUrl;
//     httpClient.timeout = const Duration(seconds: 30);
//     httpClient.addRequestModifier<dynamic>((request) {
//       String? accessToken = GetStorage().read('accessToken');

//       if (accessToken != null) {
//         request.headers['Authorization'] = 'Bearer $accessToken';
//       }

//       return request;
//     });
//   }
// }

import 'package:app_staff_order_khaothong_hill/config/config.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class BaseService extends GetConnect {
  @override
  void onInit() {
    super.onInit();
    initializeHttpClient();

    ApiConfig.baseUrlStream.listen((_) {
      reinitialize();
    });
  }

  void initializeHttpClient() {
    httpClient.baseUrl = ApiConfig.baseUrl;
    httpClient.timeout = const Duration(seconds: 30);
    httpClient.addRequestModifier<dynamic>((request) {
      String? accessToken = GetStorage().read('accessToken');

      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      return request;
    });
  }

  void reinitialize() {
    httpClient.baseUrl = ApiConfig.baseUrl;
    print('Service reinitialized with base URL: ${ApiConfig.baseUrl}');
  }
}
