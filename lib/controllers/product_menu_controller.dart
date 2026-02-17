import 'dart:developer';

import 'package:app_staff_order_khaothong_hill/controllers/counter_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/language_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/tabbar_controller.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_order_models.dart';
import 'package:app_staff_order_khaothong_hill/models/tab_model.dart';
import 'package:app_staff_order_khaothong_hill/services/menu_order.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum DataState { loading, loaded, error }

class MenuOrderController extends GetxController {
  final LanguageController languageController = Get.find<LanguageController>();
  final MenuOrderService _menuOrderService = Get.put(MenuOrderService());
  Rx<DataState> dataState = DataState.loading.obs;
  final CounterController _counterController =
      Get.put(CounterController(0), tag: 'orderTab');
  final CustomTabController _tabController = Get.put(CustomTabController());
  CustomTabController get tabController => _tabController;
  CounterController get counterController => _counterController;
  RxList<CategoryGroup> categoryGroups = <CategoryGroup>[].obs;

  RxList<MenuItem> menuItems = <MenuItem>[].obs;
  RxMap<String, List<MenuItem>> itemsForCategory =
      <String, List<MenuItem>>{}.obs;
  final Map<String, CounterController> counterControllers = {};
  final RxString searchQuery = ''.obs;
  late TextEditingController searchTextController;
  final Rx<MenuItem?> selectedItem = Rx<MenuItem?>(null);
  final RxMap<String, bool> loadedCategories = <String, bool>{}.obs;
  RxList<dynamic> allCategories = <dynamic>[].obs;
  RxString selectTabTitle = "".obs;
  String getImageUrlByProductId(int productId) {
    final matchingItem =
        menuItems.firstWhereOrNull((item) => item.id == productId);
    return matchingItem?.imageUrl ?? '';
  }

  Rx<CategoryGroup?> selectedGroup = Rx<CategoryGroup?>(null);

  @override
  void onInit() {
    super.onInit();
    searchTextController = TextEditingController();
    fetchCategories();
    fetchCategoryGroups();
  }

  void setSelectedGroup(CategoryGroup group) {
    selectedGroup.value = group;
  }

  void clearSelectedItem() {
    selectedItem.value = null;
  }

  void filterCategoriesByGroup(CategoryGroup? group) {
    selectedGroup.value = group;
    menuItems.clear();
    itemsForCategory.clear();

    if (group == null) {
      final List<TabModel> allTabTitles = allCategories.map((category) {
        return TabModel(
          category['CatNameTH'].toString(),
          category['CatNameEN'].toString(),
          category['CatName'].toString(),
        );
      }).toList();

      _tabController.updateTabs(allTabTitles);
      loadedCategories.clear();
      for (var category in allCategories) {
        loadedCategories[category['CatName'].toString()] = false;
      }

      if (allTabTitles.isNotEmpty) {
        loadCategoryProducts(allTabTitles[0].name);
      }
      return;
    }

    final filteredCategories = allCategories
        .where((category) => category['GroupCatId'] == group.groupCatId)
        .toList();

    final List<TabModel> tabTitles = filteredCategories.map((category) {
      return TabModel(
        category['CatNameTH'].toString(),
        category['CatNameEN'].toString(),
        category['CatName'].toString(),
      );
    }).toList();
    if (tabTitles.isNotEmpty) {
      _tabController.updateTabs(tabTitles);
      loadedCategories.clear();

      for (var category in filteredCategories) {
        loadedCategories[category['CatName'].toString()] = false;
      }

      loadCategoryProducts(tabTitles[0].name);
    }
  }

  Future<void> fetchCategoryGroups() async {
    try {
      final response = await _menuOrderService.getCategoryGroup(9999);
      if (response.statusCode == 200 && response.body['status'] == 'SUCCESS') {
        final List<dynamic> data = response.body['data'];
        categoryGroups.value = data
            .map((item) => CategoryGroup.fromJson(item))
            .toList()
          ..sort((a, b) => a.groupCatSort.compareTo(b.groupCatSort));
      }
    } catch (e) {
      print('Error loading category groups: $e');
    }
  }

  Future<void> fetchCategories() async {
    try {
      dataState.value = DataState.loading;
      final zoneId = Get.arguments['zoneId'] ?? 1;

      final categoryResponse =
          await _menuOrderService.getCategory(9999, zoneId);
      if (categoryResponse.statusCode == 200) {
        final categories = categoryResponse.body['data'] as List<dynamic>;
        allCategories.value = categories;

        if (selectedGroup.value != null) {
          // เปลี่ยนจากการส่ง groupCatId เป็นส่ง CategoryGroup object ทั้งตัว
          filterCategoriesByGroup(selectedGroup.value);
        } else {
          // กรณีไม่มี group ที่เลือก (All)
          filterCategoriesByGroup(null);
        }
      }
      dataState.value = DataState.loaded;
    } catch (e) {
      print('Error fetching categories: $e');
      dataState.value = DataState.error;
    }
  }

  Future<void> loadCategoryProducts(String categoryName) async {
    if (loadedCategories[categoryName] == true) {
      return;
    }

    try {
      final tableId = Get.arguments != null ? Get.arguments['tableId'] ?? 0 : 0;
      final zoneId = Get.arguments != null ? Get.arguments['zoneId'] ?? 1 : 1;

      const memId = 0;

      final category =
          allCategories.firstWhere((cat) => cat['CatName'] == categoryName);

      final catId = category['CatID'];
      final productResponse =
          await _menuOrderService.getProduct(catId, zoneId, memId, tableId);

      if (productResponse.statusCode == 200) {
        final List<dynamic> data = productResponse.body['data'];
        final newMenuItems = await Future.wait(
          data.map((product) async {
            final productId = product['ProductID'] != null &&
                    product['ProductID'].toString().isNotEmpty
                ? int.tryParse(product['ProductID'].toString()) ?? 0
                : 0;

            return MenuItem(
              id: productId,
              name: product['ProductName']?.toString() ?? '',
              nameTH: product['ProductNameTH']?.toString() ??
                  product['ProductName']?.toString() ??
                  '',
              nameEN: product['ProductNameEN']?.toString() ??
                  product['ProductName']?.toString() ??
                  '',
              price: product['ProductPrice']?.toString() ?? '',
              type: product['ProductCatID']?.toString() ?? '',
              requiresRemarks: false,
              imageUrl: product['ProductCRM_ImgURL']?.toString() ?? '',
            );
          }),
        );

        itemsForCategory[categoryName] = newMenuItems;
        loadedCategories[categoryName] = true;

        menuItems.value =
            itemsForCategory.values.expand((items) => items).toList();

        final catIdStr = category['CatID'].toString();
        if (!counterControllers.containsKey(catIdStr)) {
          final itemsLength = newMenuItems.length;
          final counterController = CounterController(itemsLength);
          counterControllers[catIdStr] = counterController;
          Get.put(counterController, tag: catIdStr);
        }
      }
    } catch (e) {
      log('Error loading products for $categoryName: $e');
    }
  }
}
