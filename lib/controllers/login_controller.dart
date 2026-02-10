import 'package:app_staff_order_khaothong_hill/services/login_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LoginController extends GetxController {
  final LoginService loginService = Get.put(LoginService());
  var emailAddress = ''.obs;
  var password = ''.obs;
  var passwordVisibility = false.obs;

  Future<bool> login() async {
    if (emailAddress.value.isEmpty && password.value.isEmpty) {
      Get.snackbar(
        'warning'.tr,
        'alert_warning_email_user_password'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } else if (emailAddress.value.isEmpty) {
      Get.snackbar(
        'warning'.tr,
        'alert_warning_email_user'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } else if (password.value.isEmpty) {
      Get.snackbar(
        'warning'.tr,
        'alert_warning_password'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    try {
      await GetStorage().remove('accessToken');
      await GetStorage().remove('userData');
      Response response =
          await loginService.login(emailAddress.value, password.value);
      if (response.statusCode == 200) {
        String accessToken = response.body['accessToken'];
        Map<String, dynamic> userData = response.body['data'];
        GetStorage().write('accessToken', accessToken);
        GetStorage().write('userData', userData);

        return true;
      } else if (response.statusCode == 401) {
        GetStorage().remove('accessToken');
        GetStorage().remove('userData');
        Get.offAllNamed('/login');
        return false;
      } else {
        Get.snackbar(
          'warning'.tr,
          'alert_warning_email_user_wong'.tr,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'warning'.tr,
        'alert_warning_email_user_password_wong'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }
}
