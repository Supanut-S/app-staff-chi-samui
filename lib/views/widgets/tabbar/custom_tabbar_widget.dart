import 'package:app_staff_order_khaothong_hill/controllers/language_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/product_menu_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/tabbar_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomTabBarWidget extends StatefulWidget {
  CustomTabBarWidget({Key? key}) : super(key: key);

  @override
  _CustomTabBarWidgetState createState() => _CustomTabBarWidgetState();
}

class _CustomTabBarWidgetState extends State<CustomTabBarWidget> {
  final MenuOrderController menuController = Get.find<MenuOrderController>();
  final LanguageController languageController = Get.find<LanguageController>();

  @override
  Widget build(BuildContext context) {
    final CustomTabController tabController = Get.find<CustomTabController>();
    final screenWidth = MediaQuery.of(context).size.width;
    final defaultTabController = DefaultTabController.of(context);

    if (defaultTabController != null) {
      defaultTabController.addListener(() {
        if (!defaultTabController.indexIsChanging) {
          menuController.selectTabTitle.value =
              tabController.tabTitles[defaultTabController.index].name;
          menuController
              .loadCategoryProducts(menuController.selectTabTitle.value);
        }
      });
    }

    return GetX<CustomTabController>(
      builder: (controller) {
        if (controller.tabTitles.isEmpty) {
          return const SizedBox.shrink();
        }

        final int maxTabs = 5;
        final bool isScrollable = controller.tabTitles.length > maxTabs;

        return Column(
          children: [
            SizedBox(
              height: 50,
              child: Obx(() => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        children: [
                          _buildCategoryTab(
                              text: 'all'.tr,
                              isSelected:
                                  menuController.selectedGroup.value == null,
                              onTap: () =>
                                  menuController.filterCategoriesByGroup(null)),
                          ...menuController.categoryGroups.map(
                            (group) => _buildCategoryTab(
                              text: languageController.isThaiLanguage()
                                  ? group.groupCatNameTH ?? group.groupCatName
                                  : group.groupCatNameEN ?? group.groupCatName,
                              isSelected: menuController
                                      .selectedGroup.value?.groupCatId ==
                                  group.groupCatId,
                              onTap: () =>
                                  menuController.filterCategoriesByGroup(group),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
            ),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    width: screenWidth,
                    height: 60,
                    child: TabBar(
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.black,
                      controller: defaultTabController,
                      tabs: controller.tabTitles.map((title) {
                        return SizedBox(
                          width: isScrollable
                              ? null
                              : screenWidth / controller.tabTitles.length,
                          height: 50,
                          child: Tab(
                            child: Center(
                                child: Text(
                                    languageController.isThaiLanguage()
                                        ? title.nameTH ?? title.name
                                        : title.nameEN ?? title.name,
                                    style: const TextStyle(fontSize: 14),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis)),
                          ),
                        );
                      }).toList(),
                      indicator: const UnderlineTabIndicator(
                        borderSide: BorderSide(
                          width: 3,
                          color: AppColors.peach,
                        ),
                        insets: EdgeInsets.zero,
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      isScrollable: isScrollable,
                      labelPadding: isScrollable
                          ? const EdgeInsets.symmetric(horizontal: 20.0)
                          : EdgeInsets.zero,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Colors.grey, width: 0.1),
                    ),
                  ),
                  child: PopupMenuButton<void>(
                    icon: const Icon(Icons.arrow_drop_down, size: 30),
                    offset: const Offset(0, 20),
                    position: PopupMenuPosition.under,
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width - 32,
                      maxHeight: MediaQuery.of(context).size.height * 0.6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    itemBuilder: (context) {
                      return <PopupMenuEntry<void>>[
                        PopupMenuItem(
                          enabled: false,
                          padding: const EdgeInsets.all(8),
                          child: SizedBox(
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: SingleChildScrollView(
                              child: Obx(() => Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.start,
                                    children: [
                                      ...controller.tabTitles.map((title) {
                                        final selectedCategory =
                                            tabController.tabTitles[
                                                defaultTabController.index];
                                        final isSelected =
                                            selectedCategory == title;
                                        final backgroundColor = isSelected
                                            ? AppColors.darkRed.shade50
                                            : Colors.transparent;
                                        final textColor = isSelected
                                            ? Colors.white
                                            : Colors.black87;
                                        final borderColor = isSelected
                                            ? AppColors.darkRed.shade50
                                            : Colors.grey.shade300;

                                        return InkWell(
                                          onTap: () {
                                            Get.back();
                                            defaultTabController.index =
                                                controller.tabTitles
                                                    .indexOf(title);
                                          },
                                          child: SizedBox(
                                            width: (MediaQuery.of(context)
                                                        .size
                                                        .width -
                                                    80) /
                                                4,
                                            height: 60,
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: backgroundColor,
                                                border: Border.all(
                                                  color: borderColor,
                                                  width: isSelected ? 2 : 1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                boxShadow: isSelected
                                                    ? [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withOpacity(0.2),
                                                          spreadRadius: 1,
                                                          blurRadius: 3,
                                                          offset: const Offset(
                                                              0, 2),
                                                        )
                                                      ]
                                                    : null,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  languageController
                                                          .isThaiLanguage()
                                                      ? title.nameTH ??
                                                          title.name
                                                      : title.nameEN ??
                                                          title.name,
                                                  style: TextStyle(
                                                    color: textColor,
                                                    fontSize: 13,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ],
                                  )),
                            ),
                          ),
                        ),
                      ];
                    },
                  ),
                ),
              ],
            )
          ],
        );
      },
    );
  }

  Widget _buildCategoryTab({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.peach : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.peach : Colors.grey,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
