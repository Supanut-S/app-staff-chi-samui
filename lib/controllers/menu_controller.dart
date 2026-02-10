import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:app_staff_order_khaothong_hill/services/shop_zone_service.dart';

class MenuItemController extends GetxController {
  final ShopZoneService shopZoneService = Get.put(ShopZoneService());
  var menuItems = List<Map<String, dynamic>>.empty(growable: true).obs;
  var filteredMenuItems = List<Map<String, dynamic>>.empty(growable: true).obs;
  final storage = GetStorage();
  int getSelectedZoneId() {
    if (menuItems.isNotEmpty) {
      return menuItems[0]['ZoneID'];
    }
    return 0;
  }

  @override
  void onInit() {
    super.onInit();
    checkTokenAndFetchMenuItems();
  }

  void checkTokenAndFetchMenuItems() {
    String? accessToken = GetStorage().read('accessToken');
    dynamic userData = GetStorage().read('userData');

    if (accessToken != null && userData != null) {
      fetchMenuItems();
    } else {
      GetStorage().remove('userData');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed('/login');
      });
    }
  }

  Future<void> checkAndNavigateAfterLogin() async {
    await fetchMenuItems();
    Get.back();
    if (menuItems.length == 1) {
      int zoneId = menuItems[0]['ZoneID'];

      Response<dynamic> tableResponse =
          await shopZoneService.getTableZones(1, zoneId);
      if (tableResponse.status.code == 200) {
        dynamic tableResponseBody = tableResponse.body;
        if (tableResponseBody is Map<String, dynamic> &&
            tableResponseBody.containsKey('data')) {
          List<dynamic> tableData = tableResponseBody['data'];
          final tableCount = tableData.length;
          storage.write('tableCount', tableCount);
          if (tableData.length == 1) {
            final tableId = tableData[0]['TableID'];
            final tableName = tableData[0]['TableName']?.toString() ?? '';
            final storeName = menuItems[0]['title'];

            storage.write('tableId', tableId);
            storage.write('tableName', tableName);
            storage.write('zoneId', zoneId);
            storage.write('storeName', storeName);

            Get.offNamed('/main-menu', arguments: {
              'storeName': menuItems[0]['title'],
              'zoneId': zoneId,
              'tableId': tableId,
              'tableName': tableName,
              'showBackButton': false,
            });

            storage.write('showBackButton', false);

            return;
          }
          Get.toNamed('/select-table', arguments: {
            'zoneId': zoneId,
            'tableData': tableData,
            'storeName': menuItems[0]['title'],
            'showBackButton': false,
          });
          storage.write('showBackButton', true);
          return;
        }
      }
      Get.offNamed('/main-menu', arguments: {
        'storeName': menuItems[0]['title'],
        'zoneId': zoneId,
      });
    } else {
      Get.toNamed('/select-store');
    }
  }

  Future<void> fetchMenuItems() async {
    String branchId = '1';
    String userId = GetStorage().read('userData')['UserID'].toString();
    try {
      Response<dynamic> response =
          await shopZoneService.getShopZones(branchId, userId);
      if (response.status.code == 200) {
        dynamic responseBody = response.body;
        if (responseBody is Map<String, dynamic> &&
            responseBody.containsKey('data')) {
          List<dynamic> data = responseBody['data'];
          menuItems.value = data.map((item) {
            return {
              'title': item['ZoneName'],
              'imagePath': 'assets/images/thanvasu_logo.png',
              'ZoneID': item['ZoneID'],
            };
          }).toList();
          filteredMenuItems.value = menuItems;
        } else {
          print('Invalid response format');
        }
      } else if (response.status.code == 401) {
        GetStorage().remove('accessToken');
        GetStorage().remove('userData');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.offAllNamed('/login');
        });
      } else {
        print('API error: ${response.status.code}');
      }
    } catch (e) {
      print('Exception: $e');
    }
  }

  void filterMenuItems(String query) {
    if (query.isEmpty) {
      filteredMenuItems.value = menuItems;
    } else {
      filteredMenuItems.value = menuItems
          .where((item) => item['title']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    }
  }
}
