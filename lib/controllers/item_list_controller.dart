import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

class ItemlistController extends GetxController {
  var itemData = <Map<String, dynamic>>[].obs;
  final OrderService orderService = Get.put(OrderService());
  var isLoading = true.obs;
  void updateItemData(List<Map<String, dynamic>> newItemData) {
    itemData.assignAll(newItemData);
  }

  final storage = GetStorage();
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> fetchOrdersFromAPI() async {
    try {
      final tableId = storage.read('tableId');
      int trnId = 0;
      int zoneId = Get.arguments['zoneId'] ?? storage.read('zoneId');
      int userId = GetStorage().read('userData')['UserID'];
      int statusId = 100;
      isLoading.value = true;

      Response response =
          await orderService.getOrders(trnId, tableId, userId, statusId);

      if (response.statusCode == 200) {
        List<dynamic> apiData = response.body['data'];

        List<Map<String, dynamic>> storePayments = apiData.map((item) {
          DateTime orderDate = DateTime.parse(item['BillDateTime']);
          return {
            'orderNo': item['BillNo'],
            'date': DateFormat('dd MMM yyyy').format(orderDate),
            'orderType': item['BillTable'],
            'amount': item['BillAmount'].toDouble(),
            'status': item['BillStatus'],
            'statusId': item['BillOrderStatus']?.toString() ?? '',
          };
        }).toList();

        updateItemData(storePayments);
      } else {
        print('Failed to fetch orders: ${response.statusText}');
      }
    } catch (e) {
      print('Exception occurred: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
