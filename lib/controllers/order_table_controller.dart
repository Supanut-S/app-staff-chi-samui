import 'package:app_staff_order_khaothong_hill/services/member_service.dart';
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class OrdertableDetailController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final MemberService _memberService = Get.find<MemberService>();
  RxList<Map<String, dynamic>> orderItems = RxList<Map<String, dynamic>>([]);
  RxBool isLoading = true.obs;
  final storage = GetStorage();
  final totalOrderQty = 0.obs;
  var memberInfo = ''.obs;

  var tempMemberInfo = ''.obs;

  void setTempMemberInfo(String info) {
    tempMemberInfo.value = info;
  }

  void clearShippingInfo() {
    tempMemberInfo.value = '';
    memberInfo.value = '';
  }

  RxMap<String, dynamic> orderHeaderData = RxMap<String, dynamic>();

  Future<void> fetchOrderHeaderData() async {
    final userId = GetStorage().read('userData')['UserID'];
    final tableId = GetStorage().read('tableId');
    final orderHeaderResponse =
        await _orderService.getOrderHeader(tableId, 1, userId, -1);
    if (orderHeaderResponse.isOk &&
        orderHeaderResponse.body['data'] is List &&
        orderHeaderResponse.body['data'].isNotEmpty) {
      orderHeaderData.value = orderHeaderResponse.body['data'][0];
    }
  }

  void clearOrderDetails() {
    orderItems.clear();
    orderHeaderData.clear();
    totalOrderQty.value = 0;
    update();
  }

  Future<void> updateMemberInfo() async {
    if (tempMemberInfo.value.isEmpty) return;
    try {
      final response = await _memberService.putMemberpoint({
        "strSearch": tempMemberInfo.value,
        "groupRestId": 0,
        "statusRestAllUse": "Y",
        "tableId": storage.read('tableId') ?? 1
      });

      if (response.isOk) {
        final memberData = response.body['data'];
        memberInfo.value =
            '${memberData['memberName']} - ${memberData['memberPoints']} points';
      } else {
        memberInfo.value = 'Member not found';
      }
    } catch (e) {
      print('Error updating member info: $e');
      memberInfo.value = 'Error occurred';
    }
  }

  void updateTotalOrderQty() {
    int total = 0;
    for (var item in orderItems) {
      total += (item['OrderQTY'] as num).toInt();
    }
    totalOrderQty.value = total;
  }

  @override
  void onReady() {
    super.onReady();
    fetchOrderItems();
  }

  Future<void> fetchOrderItems([int? proFlagSend = 0]) async {
    isLoading.value = true;
    final tableId = storage.read('tableId');
    final branchId = 1;
    final flagLang = 'TH';
    final proGroupCatId = 0;
    final memId = 0;
    final orderSubId = -1;

    try {
      final response = await _orderService.getDetail(
        tableId,
        branchId,
        flagLang,
        proGroupCatId,
        proFlagSend!,
        memId,
        orderSubId,
      );

      if (response.isOk) {
        final List<dynamic> data = response.body['data'];
        orderItems.value =
            data.map((item) => Map<String, dynamic>.from(item)).toList();
      } else {
        print('Failed to fetch order items');
      }
    } catch (e) {
      print('Error fetching order items: $e');
    } finally {
      isLoading.value = false;
      updateTotalOrderQty();
    }
  }

  Future<void> fetchOrderItemsOne() async {
    isLoading.value = true;
    final tableId = storage.read('tableId');
    final branchId = 1;
    final flagLang = 'TH';
    final proGroupCatId = 0;
    final proFlagSend = 1;
    final memId = 0;
    final orderSubId = -1;

    try {
      final response = await _orderService.getDetail(
        tableId,
        branchId,
        flagLang,
        proGroupCatId,
        proFlagSend,
        memId,
        orderSubId,
      );

      if (response.isOk) {
        final List<dynamic> data = response.body['data'];
        final Map<String, Map<String, dynamic>> combinedItems = {};

        for (var item in data) {
          final productId = item['ProductID'].toString();
          if (combinedItems.containsKey(productId)) {
            combinedItems[productId]!['OrderQTY'] =
                (combinedItems[productId]!['OrderQTY'] as num) +
                    (item['OrderQTY'] as num);
          } else {
            combinedItems[productId] = Map<String, dynamic>.from(item);
          }
        }

        orderItems.value = combinedItems.values.toList();
      } else {
        print('Failed to fetch order items');
      }
    } catch (e) {
      print('Error fetching order items: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> getItemsWithFlagSendOne() {
    return orderItems.where((item) => item['FlagSend'] == 1).toList();
  }
}
