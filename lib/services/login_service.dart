import 'package:app_staff_order_khaothong_hill/config/config.dart';
import 'package:get/get.dart';

class LoginService extends GetConnect {
  Future<Response> login(String username, String password) async {
    final body = {
      'username': username,
      'password': password,
    };

    final url = ApiConfig.getFullUrl('auth/member').toString();
    return await post(url, body);
  }
}
