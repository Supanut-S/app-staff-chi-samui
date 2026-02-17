import 'package:app_staff_order_khaothong_hill/controllers/language_controller.dart';
import 'package:app_staff_order_khaothong_hill/models/tab_model.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/controllers/product_menu_controller.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_order_models.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/menuitem/menu_order_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/search/search_widgets.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/tabbar/custom_tabbar_widget.dart';

class MenuOrderPage extends StatelessWidget {
  final LanguageController languageController = Get.find<LanguageController>();
  final Function(int) onChangeSelectedIndex;

  MenuOrderPage({Key? key, required this.onChangeSelectedIndex})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetX<MenuOrderController>(
      init: MenuOrderController(),
      builder: (controller) {
        return DefaultTabController(
          length: controller.tabController.tabTitles.length,
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              body: Column(
                children: <Widget>[
                  CustomTabBarWidget(),
                  Obx(() {
                    if (controller.dataState.value == DataState.loaded) {
                      return SearchTextField(
                        controller: controller.searchTextController,
                        onChanged: (query) {
                          controller.searchQuery.value = query;
                          if (query.isEmpty) {
                            controller.clearSelectedItem();
                          }
                        },
                        onClear: () {
                          controller.clearSelectedItem();
                        },
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        controller.dataState.value = DataState.loading;
                        await controller.fetchCategories();
                      },
                      child: Obx(() {
                        if (controller.dataState.value == DataState.loading) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.navi));
                        } else {
                          return controller.searchQuery.value.isNotEmpty
                              ? _buildSearchResultsView(controller)
                              : _buildTabBarView(controller);
                        }
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResultsView(MenuOrderController controller) {
    return Builder(builder: (context) {
      List<MenuItem> loadedItems =
          controller.itemsForCategory.values.expand((i) => i).toList();
      List<MenuItem> filteredItems =
          _filterItems(loadedItems, controller.searchQuery.value);

      List<TabModel> unloadedTabs = controller.tabController.tabTitles
          .where((tab) => !(controller.loadedCategories[tab.name] ?? false))
          .toList();

      if (filteredItems.isEmpty && unloadedTabs.isNotEmpty) {
        return FutureBuilder(
          future: Future.wait(unloadedTabs
              .map((tab) => controller.loadCategoryProducts(tab.name))),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: AppColors.navi));
            }
            loadedItems =
                controller.itemsForCategory.values.expand((i) => i).toList();
            filteredItems =
                _filterItems(loadedItems, controller.searchQuery.value);

            return _buildSearchListView(filteredItems, controller, context);
          },
        );
      }

      return _buildSearchListView(filteredItems, controller, context);
    });
  }

  Widget _buildSearchListView(List<MenuItem> items,
      MenuOrderController controller, BuildContext context) {
    return items.isEmpty
        ? Center(child: Text('no_search_results'.tr))
        : ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) =>
                _buildListItem(items[index], controller, context),
          );
  }

  Widget _buildListItem(
      MenuItem item, MenuOrderController controller, BuildContext context) {
    return ListTile(
      leading: item.imageUrl.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                item.imageUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/thanvasu_logo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
            )
          : Image.asset(
              'assets/images/thanvasu_logo.png',
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
      title: Text(languageController.isThaiLanguage()
          ? item.nameTH ?? item.name
          : item.nameEN ?? item.name),
      subtitle: Text('฿${item.price}'),
      onTap: () {
        int tabIndex = controller.tabController.tabTitles.indexWhere(
            (tab) => controller.itemsForCategory[tab]?.contains(item) ?? false);
        if (tabIndex != -1) {
          DefaultTabController.of(context).animateTo(tabIndex);
          controller.selectedItem.value = item;
          controller.searchTextController.value = TextEditingValue(
            text: item.name,
            selection: TextSelection.collapsed(offset: item.name.length),
          );
          controller.searchQuery.value = '';
        }
      },
    );
  }

  Widget _buildTabBarView(MenuOrderController controller) {
    return TabBarView(
      children: controller.tabController.tabTitles.map((tab) {
        return Obx(() {
          if (!(controller.loadedCategories[tab.name] ?? false)) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.navi));
          }

          List<MenuItem> items = controller.itemsForCategory[tab.name] ?? [];
          if (controller.selectedItem.value != null &&
              items.contains(controller.selectedItem.value)) {
            items = [controller.selectedItem.value!];
          }

          return items.isEmpty
              ? Center(child: Text('no_cat_order'.tr))
              : OrderTabWidget(
                  category: languageController.isThaiLanguage()
                      ? tab.nameTH ?? tab.name
                      : tab.nameEN ?? tab.name,
                  items: items,
                  controller: controller.counterController,
                  onChangeSelectedIndex: onChangeSelectedIndex,
                );
        });
      }).toList(),
    );
  }

  // List<MenuItem> _filterItems(List<MenuItem> items, String query) {
  //   if (query.isEmpty) return items;
  //   return items
  //       .where((item) => item.name.toLowerCase().contains(query.toLowerCase()))
  //       .toList();
  // }

  List<MenuItem> _filterItems(List<MenuItem> items, String query) {
    if (query.isEmpty) return items;

    query = query.toLowerCase();

    return items.where((item) {
      final nameMatch = item.name.toLowerCase().contains(query);

      final isNumericQuery = int.tryParse(query) != null;
      final productImageMatch = isNumericQuery &&
          item.productImage != null &&
          item.productImage!.contains(query);

      return nameMatch || productImageMatch;
    }).toList();
  }
}
