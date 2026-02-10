import 'package:app_staff_order_khaothong_hill/models/menu_detail_models.dart';
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_order_models.dart';

class PurchaseController extends GetxController {
  var cartItems = <MenuItem>[].obs;
  var cartQuantities = <int>[].obs;
  var cartOptions = <MenuOption>[].obs;
  var isLoading = true.obs;
  var tax = 0.0.obs;
  final serviceCharge = 0.0.obs;
  final rounding = 0.0.obs;
  final OrderService _orderService = Get.find<OrderService>();

  double get subtotal {
    return cartItems.asMap().entries.fold(0.0, (total, entry) {
      int index = entry.key;
      MenuItem item = entry.value;
      return total + (double.tryParse(item.price) ?? 0) * cartQuantities[index];
    });
  }

  double get total {
    double totalBeforeRounding = subtotal + tax.value + serviceCharge.value;
    double roundedTotal = (totalBeforeRounding / 1).ceil() * 1.0;
    rounding.value = roundedTotal - totalBeforeRounding;
    return roundedTotal;
  }

  void removeFromCart(MenuItem item) {
    int index = cartItems.indexOf(item);
    if (index != -1) {
      cartItems.removeAt(index);
      cartQuantities.removeAt(index);
    }
    update();
  }

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> fetchOrderDetails(int trnId) async {
    try {
      isLoading.value = true;
      final response = await _orderService.getOrdersList(trnId);
      if (response.statusCode == 200 && response.body['status'] == 'SUCCESS') {
        final data = response.body['data'] as Map<String, dynamic>;
        final orderItems = data['detail'] as List<dynamic>;
        final headerData = data['header'] as Map<String, dynamic>;

        cartItems.value = orderItems.map((item) {
          return MenuItem(
            name: item['ProductName'] ?? '',
            nameTH: item['ProductNameTH'] ?? item['ProductName'] ?? '',
            nameEN: item['ProductNameEN'] ?? item['ProductName'] ?? '',
            price: ((item['SalesAmount'] as num?) ?? 0).toStringAsFixed(2),
            id: item['ProductID'] ?? 0,
            remark: item['TrnRemark'] ?? '',
            type: '',
            imageUrl: item['ProductCRM_ImgURL'] ?? '',
          );
        }).toList();

        cartQuantities.value =
            orderItems.map((item) => item['SalesQTY'] as int? ?? 0).toList();
        cartOptions.value = List.generate(orderItems.length,
            (index) => MenuOption(description: '', price: 0, id: 0));

        if (headerData.containsKey('2')) {
          final serviceChargeInfo = headerData['2'];
          serviceCharge.value =
              (serviceChargeInfo['SalesAmount'] as num?)?.toDouble() ?? 0.0;
        }
        if (headerData.containsKey('3')) {
          final taxInfo = headerData['3'];
          tax.value = (taxInfo['SalesAmount'] as num?)?.toDouble() ?? 0.0;
        }

        update();
      } else {
        print('Error: Invalid response format or unsuccessful status');
      }
    } catch (e) {
      print('Error fetching order details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
