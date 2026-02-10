import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/services/payment_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:app_staff_order_khaothong_hill/controllers/item_list_controller.dart';

class OrderStatusController extends GetxController {
  final PaymentService _paymentService = Get.find<PaymentService>();
  final ItemlistController itemlistController = Get.find<ItemlistController>();

  @override
  void onReady() {
    super.onReady();
    itemlistController.fetchOrdersFromAPI();
  }

  Future<void> updateOrderStatus(String orderNo, String statusId,
      [String priceFormatter = '']) async {
    print('priceFormatter $priceFormatter');
    print('statusId $statusId');
    final data = {
      "trnId": orderNo,
      "statusId": statusId,
      "remark": priceFormatter.toString(),
      "userId": GetStorage().read('userData')['UserID'].toString()
    };
    print('data $data');
    final response = await _paymentService.putStatus(data);
    if (response.isOk) {
      Get.snackbar(
        'succeed'.tr,
        'order_status_updated'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Future.delayed(Duration(seconds: 2), () {
        Get.until((route) => Get.currentRoute == '/main-menu');
        itemlistController.fetchOrdersFromAPI();
      });
    } else {
      Get.snackbar(
        'error'.tr,
        'order_status_update_failed'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
