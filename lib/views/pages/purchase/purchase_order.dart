import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:app_staff_order_khaothong_hill/controllers/item_list_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/language_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/notification_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/purchase/detail/purchase_detail_page.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/card/payment_card_widget.dart';

import '../../widgets/colors/thanvasuApp_colors.dart';

class PurchaseOrderPage extends StatefulWidget {
  const PurchaseOrderPage({super.key});

  @override
  _PurchaseOrderPageState createState() => _PurchaseOrderPageState();
}

class _PurchaseOrderPageState extends State<PurchaseOrderPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final ItemlistController itemlistController = Get.put(ItemlistController());
  final TextEditingController searchController = TextEditingController();
  final NotificationController notificationController = Get.find();
  final LanguageController languageController = Get.find<LanguageController>();
  final storage = GetStorage();

  List<String> tabKeys = [
    'all',
    'waittng_order',
    'prepare_order',
    'waiting_receive',
    'succeed',
    // 'cancel'
  ];

  int waitingCount = 0;
  int preparingCount = 0;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: tabKeys.length, vsync: this);
    itemlistController.fetchOrdersFromAPI();

    itemlistController.itemData.listen((storePayments) {
      int waitingCount = storePayments
          .where((payment) => payment['statusId']?.toString() == '0')
          .length;
      int _tableCount = GetStorage().read('tableCount');
      int purchaseOrderIndex = _tableCount > 1 ? 3 : 2;
      notificationController.updateNotificationCountForPage(
          purchaseOrderIndex.toString(), waitingCount);
    });

    ever(languageController.currentLanguage, (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    itemlistController.fetchOrdersFromAPI();
  }

  // Method สำหรับสร้าง tab labels แบบ dynamic
  List<String> _getTabLabels() {
    return tabKeys.map((key) => key.tr).toList();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          await itemlistController.fetchOrdersFromAPI();
          return true;
        },
        child: GestureDetector(
          onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
          child: Scaffold(
            body: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  controller: tabController,
                  tabs: _getTabLabels().map((tab) => Tab(text: tab)).toList(),
                ),
                Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 40.0),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'search'.tr,
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.0),
                            borderSide: const BorderSide(
                              color: Colors.blue,
                              width: 1.0,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 12.0),
                          isDense: true,
                        ),
                      ),
                    )),
                Expanded(
                  child: TabBarView(
                    controller: tabController,
                    children: tabKeys
                        .map((tabKey) => OrderListTab(
                              tabKey: tabKey,
                              searchQuery: searchController.text,
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}

class OrderListTab extends StatefulWidget {
  final String tabKey;
  final String searchQuery;

  OrderListTab({required this.tabKey, required this.searchQuery});

  @override
  _OrderListTabState createState() => _OrderListTabState();
}

class _OrderListTabState extends State<OrderListTab> {
  @override
  Widget build(BuildContext context) {
    final ItemlistController itemlistController = Get.find();

    return Obx(() {
      if (itemlistController.isLoading.value) {
        return const Center(
          child: const CircularProgressIndicator(color: AppColors.navi),
        );
      }

      if (itemlistController.itemData.isEmpty) {
        return Center(
          child: Text('none_orders'.tr),
        );
      }

      List<Map<String, dynamic>> filteredItems =
          itemlistController.itemData.where((item) {
        bool matchesSearchQuery = item['orderNo']
                .toString()
                .toLowerCase()
                .contains(widget.searchQuery.toLowerCase()) ||
            item['orderType']
                .toString()
                .toLowerCase()
                .contains(widget.searchQuery.toLowerCase());

        // ใช้ tabKey แทน translated string สำหรับการเปรียบเทียบ
        if (widget.tabKey == 'all') {
          return matchesSearchQuery;
        }

        String? statusId = item['statusId']?.toString();
        if (widget.tabKey == 'waittng_order' && statusId == '0') {
          return matchesSearchQuery;
        } else if (widget.tabKey == 'prepare_order' && statusId == '1') {
          return matchesSearchQuery;
        } else if (widget.tabKey == 'waiting_receive' && statusId == '2') {
          return matchesSearchQuery;
        } else if (widget.tabKey == 'succeed' && statusId == '3') {
          return matchesSearchQuery;
        } else if (widget.tabKey == 'cancel' &&
            statusId != null &&
            statusId == '4') {
          return matchesSearchQuery;
        } else {
          return false;
        }
      }).toList();

      if (filteredItems.isEmpty) {
        return Center(
          child: Text('none_orders'.tr),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          await itemlistController.fetchOrdersFromAPI();
        },
        child: ListView.builder(
          itemCount: filteredItems.length,
          itemBuilder: (context, index) {
            var item = filteredItems[index];

            return InkWell(
              onTap: () {
                DateTime orderDate =
                    DateFormat('dd MMM yyyy').parse(item['date']);

                Get.to(() => PurchaseDetailPage(
                      orderNo: item['orderNo'],
                      orderByName: item['orderType'],
                      orderDate: orderDate,
                      status: item['status'],
                      statusId: item['statusId']?.toString() ?? '',
                    ));
              },
              child: CustomCard(
                orderNo: item['orderNo'],
                date: item['date'],
                orderByName: item['orderType'],
                amount: (item['amount'] as num).toDouble(),
                status: item['status'] ?? 'Unknown Status',
                statusId: item['statusId']?.toString(),
              ),
            );
          },
        ),
      );
    });
  }
}
