import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/controllers/menu_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/appbar/appbar_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/menuitem/menu_item_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/search/search_widgets.dart';
import 'package:get_storage/get_storage.dart';

class SelectStorePage extends StatefulWidget {
  const SelectStorePage({Key? key}) : super(key: key);

  @override
  _SelectStorePageState createState() => _SelectStorePageState();
}

class _SelectStorePageState extends State<SelectStorePage> {
  final MenuItemController menuController = Get.put(MenuItemController());
  final TextEditingController searchController = TextEditingController();
  final storage = GetStorage();

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      menuController.filterMenuItems(searchController.text);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> handleStoreSelection(Map<String, dynamic> item) async {
    int branchId = 1;
    int zoneId = item['ZoneID'] ?? 0;
    String storeName = item['title'];

    try {
      Response<dynamic> response =
          await menuController.shopZoneService.getTableZones(branchId, zoneId);

      if (response.status.code == 200) {
        dynamic responseBody = response.body;
        if (responseBody is Map<String, dynamic> &&
            responseBody.containsKey('data')) {
          List<dynamic> tableData = responseBody['data'];
          final tableCount = tableData.length;
          storage.write('tableCount', tableCount);

          if (tableData.length == 1) {
            final tableId = tableData[0]['TableID'];
            storage.write('previousPage', 'select-store');
            storage.write('tableId', tableId);
            storage.write('zoneId', zoneId);
            storage.write('storeName', storeName);
            final tableName = tableData[0]['TableName']?.toString() ?? '';

            Get.toNamed('/main-menu', arguments: {
              'zoneId': zoneId,
              'tableId': tableId,
              'tableName': tableName,
              'storeName': storeName,
            });
          } else if (tableData.isNotEmpty) {
            storage.write('previousPage', 'select-store');
            Get.toNamed('/select-table', arguments: {
              'zoneId': zoneId,
              'tableData': tableData,
              'storeName': storeName,
            });
          } else {
            Get.toNamed('/main-menu', arguments: {
              'storeName': storeName,
            });
          }
        } else {
          Get.toNamed('/main-menu', arguments: {
            'storeName': storeName,
          });
        }
      } else {
        Get.toNamed('/main-menu', arguments: {
          'storeName': storeName,
        });
      }
      storage.write('previousPage', 'select-store');
    } catch (e) {
      Get.snackbar('Error', 'An error occurred. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: CustomAppBar(
            title: 'select_store'.tr, showBackButton: false, showLogout: true),
        body: Column(
          children: [
            SearchTextField(
              controller: searchController,
              onChanged: menuController.filterMenuItems,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: menuController.filteredMenuItems.length,
                    itemBuilder: (context, index) {
                      final item = menuController.filteredMenuItems[index];
                      return MenuItemWidget(
                        title: item['title'],
                        imagePath: item['imagePath'],
                        onTap: () => handleStoreSelection(item),
                      );
                    },
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
