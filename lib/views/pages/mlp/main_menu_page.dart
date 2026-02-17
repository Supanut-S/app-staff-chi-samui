import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/item_list_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/language_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/menu_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/order_table_controller.dart';
import 'package:app_staff_order_khaothong_hill/data/purchase_order_mock_data.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/order/order_table_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/controllers/notification_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/cart/cart_order_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/menu/menu_order_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/purchase/purchase_order.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/summary/summary_page.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/appbar/appbar_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/navbar/bottom_navigation_widget.dart';
import 'package:get_storage/get_storage.dart';

class MainMenuPage extends StatefulWidget {
  const MainMenuPage({super.key});

  @override
  _MainMenuPageState createState() => _MainMenuPageState();
}

class _MainMenuPageState extends State<MainMenuPage> {
  int _selectedIndex = 0;
  int _tableCount = 0;
  final storage = GetStorage();
  late List<bool> _showBackButton;
  final List<bool> _showAppBar = [true, true, true, true, true];
  late List<bool> _showNoti;
  late List<bool> _showLogout;
  String? _previousPage;

  final NotificationController notificationController =
      Get.find<NotificationController>();
  final CartController cartController = Get.put(CartController());
  final ItemlistController itemlistController = Get.put(ItemlistController());
  final OrdertableDetailController ordertableDetailController =
      Get.put(OrdertableDetailController());
  final MenuItemController menuController = Get.put(MenuItemController());
  final ConfigController configController = Get.put(ConfigController());
  final LanguageController languageController = Get.find<LanguageController>();

  final List<String?> _subtitles = [
    Get.arguments['tableName'],
    null,
    null,
    null,
    null,
  ];

  @override
  void initState() {
    super.initState();
    updateNotificationCount();
    ordertableDetailController.fetchOrderItems();
    final bool showBackButton = Get.arguments['showBackButton'] ?? true;
    _showBackButton = [showBackButton, false, false, false, false];
    _previousPage = Get.arguments['previousPage'];
    _tableCount = storage.read('tableCount');

    _showNoti = <bool>[].obs;
    _showLogout = <bool>[].obs;

    _updateShowNotiAndTitles();

    ever(configController.config, (_) => _updateShowNotiAndTitles());

    ever(languageController.currentLanguage, (_) {
      _updateShowNotiAndTitles();
    });
  }

  void _updateShowNotiAndTitles() {
    final configData = configController.config['data'] as List<dynamic>?;
    final showPurchaseOrderTab = configData?.firstWhereOrNull((config) =>
            config['CF_Name'] == "ST_FlagUI_Menu_Transaction")?['CF_Value'] ==
        'Y';
    final showSummaryTab = configData?.firstWhereOrNull((config) =>
            config['CF_Name'] == "ST_FlagUI_Menu_Summary")?['CF_Value'] ==
        'Y';

    List<bool> newShowNoti = [];
    List<bool> newShowLogout = [];

    newShowNoti.add(false);
    newShowLogout.add(false);

    newShowNoti.add(false);
    newShowLogout.add(false);

    if (_tableCount > 1) {
      newShowNoti.add(false);
      newShowLogout.add(false);
    }

    if (showPurchaseOrderTab) {
      newShowNoti.add(true);
      newShowLogout.add(false);
    }

    if (showSummaryTab) {
      newShowNoti.add(false);
      newShowLogout.add(true);
    }

    _showNoti.assignAll(newShowNoti);
    _showLogout.assignAll(newShowLogout);
  }

  String _getCurrentTitle(int index) {
    final configData = configController.config['data'] as List<dynamic>?;
    final showPurchaseOrderTab = configData?.firstWhereOrNull((config) =>
            config['CF_Name'] == "ST_FlagUI_Menu_Transaction")?['CF_Value'] ==
        'Y';
    final showSummaryTab = configData?.firstWhereOrNull((config) =>
            config['CF_Name'] == "ST_FlagUI_Menu_Summary")?['CF_Value'] ==
        'Y';

    switch (index) {
      case 0:
        return Get.arguments['storeName'] ?? '';
      case 1:
        return 'cart'.tr;
      case 2:
        if (_tableCount > 1) {
          return '${'table'.tr} ${Get.arguments['tableName']}';
        } else if (showPurchaseOrderTab) {
          return 'purchase_order'.tr;
        } else if (showSummaryTab) {
          return 'summary'.tr;
        }
        return '';
      case 3:
        if (_tableCount > 1 && showPurchaseOrderTab) {
          return 'purchase_order'.tr;
        } else if (showSummaryTab) {
          return 'summary'.tr;
        }
        return '';
      case 4:
        if (showSummaryTab) {
          return 'summary'.tr;
        }
        return '';
      default:
        return '';
    }
  }

  void updateNotificationCount() {
    List<Map<String, dynamic>> storePayments =
        PurchaseOrderMockData.storePayments;

    itemlistController.fetchOrdersFromAPI();
    itemlistController.itemData.listen((storePayments) {
      int waitingCount = storePayments
          .where((payment) => payment['statusId']?.toString() == '0')
          .length;
      notificationController.updateNotificationCountForPage('2', waitingCount);
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> onBackPressed() async {
    final previousPage = storage.read('previousPage');
    final storeName = storage.read('storeName');
    final zoneId = storage.read('zoneId');

    try {
      Response<dynamic> tableResponse =
          await menuController.shopZoneService.getTableZones(1, zoneId);
      if (tableResponse.status.code == 200) {
        dynamic tableResponseBody = tableResponse.body;
        if (tableResponseBody is Map<String, dynamic> &&
            tableResponseBody.containsKey('data')) {
          List<dynamic> tableData = tableResponseBody['data'];
          final CartController cartController = Get.find<CartController>();
          cartController.clearCart();
          if (previousPage == 'select-store' ||
              previousPage == 'select-table') {
            Get.offNamed('/$previousPage', arguments: {
              'tableData': tableData,
              'storeName': storeName,
              'zoneId': zoneId,
              'showBackButton': true,
            });
          } else {
            storage.write('tableData', tableData);
            Get.back(result: {'updatedTableData': true});
          }
        } else {
          print('Invalid table data format');
          Get.back();
        }
      } else {
        print('Failed to fetch table data: ${tableResponse.status.code}');
        Get.back();
      }
    } catch (e) {
      print('Error fetching table data: $e');
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          appBar: _showAppBar[_selectedIndex]
              ? CustomAppBar(
                  title: _getCurrentTitle(_selectedIndex),
                  subtitle: _subtitles.elementAt(_selectedIndex),
                  fontSize: 20,
                  showLanguage: true,
                  showLogout: _showLogout[_selectedIndex],
                  showqrcode: true,
                  showBackButton: _selectedIndex == 0
                      ? _showBackButton[0]
                      : _showBackButton[_selectedIndex],
                  onBackPressed: _selectedIndex == 0 && _previousPage != null
                      ? onBackPressed
                      : null,
                  notification: _showNoti[_selectedIndex],
                  notificationIndex: _selectedIndex,
                  notificationController: notificationController,
                )
              : null,
          body: Center(
            child: _buildPageContent(_selectedIndex),
          ),
          bottomNavigationBar: Obx(() {
            final configData =
                configController.config['data'] as List<dynamic>?;

            final String showSummaryTab = configData?.firstWhereOrNull(
                    (config) =>
                        config['CF_Name'] ==
                        "ST_FlagUI_Menu_Summary")?['CF_Value'] ??
                'Y';

            final String showPurchaseOrderTab = configData?.firstWhereOrNull(
                    (config) =>
                        config['CF_Name'] ==
                        "ST_FlagUI_Menu_Transaction")?['CF_Value'] ??
                'Y';

            List<BottomNavigationBarItem> navItems = [
              BottomNavigationBarItem(
                  icon: const Icon(Icons.menu_book_outlined), label: 'menu'.tr),
              BottomNavigationBarItem(
                icon: Obx(
                  () => _buildBadgeIcon(
                    Icons.shopping_cart,
                    Get.find<CartController>()
                        .cartQuantities
                        .fold(0, (sum, quantity) => sum + quantity),
                  ),
                ),
                label: 'cart'.tr,
              ),
              if (_tableCount > 1)
                BottomNavigationBarItem(
                  icon: Obx(() => _buildBadgeIcon(
                        Icons.payment,
                        ordertableDetailController.totalOrderQty.value,
                      )),
                  label: 'menu_order'.tr,
                ),
              if (showPurchaseOrderTab == 'Y')
                BottomNavigationBarItem(
                  icon: Obx(
                    () => _buildBadgeIcon(
                      Icons.notifications_sharp,
                      notificationController.getNotificationCountForPage('2'),
                    ),
                  ),
                  label: 'purchase_order'.tr,
                ),
              if (showSummaryTab == 'Y')
                BottomNavigationBarItem(
                  icon: const Icon(Icons.summarize_outlined),
                  label: 'summary'.tr,
                ),
            ];

            return CustomBottomNavigationBar(
              selectedIndex: _selectedIndex,
              onItemTapped: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              items: navItems,
            );
          }),
        ));
  }

  Widget _buildPageContent(int index) {
    final configData = configController.config['data'] as List<dynamic>?;
    final showSummaryTab = configData?.firstWhereOrNull((config) =>
            config['CF_Name'] == "ST_FlagUI_Menu_Summary")?['CF_Value'] ==
        'Y';
    final showPurchaseOrderTab = configData?.firstWhereOrNull((config) =>
            config['CF_Name'] == "ST_FlagUI_Menu_Transaction")?['CF_Value'] ==
        'Y';

    switch (index) {
      case 0:
        return MenuOrderPage(
          onChangeSelectedIndex: (index) {
            setState(() {
              _selectedIndex =
                  _tableCount > 1 ? index : (index >= 2 ? index - 1 : index);
            });
          },
        );
      case 1:
        return CartOrderPage();
      case 2:
        if (_tableCount > 1) {
          return const OrdertableDetailPage();
        } else if (showPurchaseOrderTab) {
          return const PurchaseOrderPage();
        } else if (showSummaryTab) {
          return SummaryPage(
            storeName: Get.arguments['storeName'],
            tableName: Get.arguments['tableName'],
          );
        } else {
          return Container();
        }
      case 3:
        if (_tableCount > 1 && showPurchaseOrderTab) {
          return const PurchaseOrderPage();
        } else if (showSummaryTab) {
          return SummaryPage(
            storeName: Get.arguments['storeName'],
            tableName: Get.arguments['tableName'],
          );
        } else {
          return Container();
        }
      case 4:
        if (showSummaryTab) {
          return SummaryPage(
            storeName: Get.arguments['storeName'],
            tableName: Get.arguments['tableName'],
          );
        } else {
          return Container();
        }
      default:
        return MenuOrderPage(
          onChangeSelectedIndex: (index) {
            setState(() {
              _selectedIndex =
                  _tableCount > 1 ? index : (index >= 2 ? index - 1 : index);
            });
          },
        );
    }
  }

  Widget _buildBadgeIcon(IconData icon, int badgeCount) {
    if (badgeCount != 0) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          Positioned(
            top: -3,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 14,
                minHeight: 14,
              ),
              child: Text(
                badgeCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    } else {
      return Icon(icon);
    }
  }
}
