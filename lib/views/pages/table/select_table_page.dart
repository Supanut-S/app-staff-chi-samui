import 'dart:async';
import 'dart:developer';
import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/appbar/appbar_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/button_payment_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/popups/customer_count_dialog.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/search/search_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:app_staff_order_khaothong_hill/controllers/menu_controller.dart';

class SelectTablePage extends StatefulWidget {
  const SelectTablePage({super.key});

  @override
  State<SelectTablePage> createState() => _SelectTablePageState();
}

class _SelectTablePageState extends State<SelectTablePage> {
  String searchQuery = '';
  final storage = GetStorage();
  final MenuItemController menuController = Get.put(MenuItemController());
  List<Map<String, dynamic>> paymentMethods = [];
  Timer? _timer;
  int? zoneId;
  final TextEditingController _searchController = TextEditingController();
  final OrderService _orderService = Get.find<OrderService>();
  String? storeName;
  bool? showBackButton;
  bool showCustomerCount = true;

  bool isPositionMode = false;

  Widget? _gridViewCache;
  Widget? _positionViewCache;
  bool _isLoading = true;

  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();

    _initializeData();
  }

  void _initializeData() {
    _searchController.text = searchQuery;

    Map<String, dynamic> arguments = Get.arguments ?? {};
    zoneId = arguments['zoneId'] as int? ?? storage.read('zoneId');
    storeName = arguments['storeName'] as String? ?? storage.read('storeName');
    showBackButton = arguments['showBackButton'] as bool? ?? true;

    if (zoneId != null) {
      storage.write('zoneId', zoneId);
      setState(() => _isLoading = true);
      loadTableData().then((_) {
        _prepareViewCaches();
        setState(() => _isLoading = false);
      });

      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        loadTableData().then((_) {
          _prepareViewCaches();
          // if (mounted) setState(() {});
        });
      });
    } else {
      log('Error: zoneId is null. Unable to load table data.');
    }
  }

  Future<void> loadTableData() async {
    if (!mounted) return;
    if (zoneId == null) {
      log('Error: zoneId is null');
      return;
    }

    try {
      Response<dynamic> tableResponse =
          await menuController.shopZoneService.getTableZones(1, zoneId!);
      if (tableResponse.status.code == 200) {
        dynamic tableResponseBody = tableResponse.body;
        if (tableResponseBody is Map<String, dynamic> &&
            tableResponseBody.containsKey('data')) {
          List<dynamic> tableData = tableResponseBody['data'];
          storage.write('tableData', tableData);
          if (mounted) {
            setState(() {
              paymentMethods = tableData.map((table) {
                final double originalX =
                    double.tryParse(table['TablePointX']?.toString() ?? '0') ??
                        0;
                final double originalY =
                    double.tryParse(table['TablePointY']?.toString() ?? '0') ??
                        0;

                final double posY = originalX;
                final double posX = originalY;

                final double sizeX =
                    double.tryParse(table['TableSizeX']?.toString() ?? '70') ??
                        70;
                final double sizeY =
                    double.tryParse(table['TableSizeY']?.toString() ?? '70') ??
                        70;

                final String tableImg = table['TableIMG']?.toString() ?? '';

                return {
                  'name': table['TableName']?.toString() ?? '',
                  'title': 'table'.tr,
                  'TableID':
                      int.tryParse(table['TableID']?.toString() ?? '') ?? 0,
                  'TableCountOrder': int.tryParse(
                          table['TableCountOrder']?.toString() ?? '') ??
                      0,
                  'TablePrintBill':
                      int.tryParse(table['TablePrintBill']?.toString() ?? '') ??
                          0,
                  'TableFCCode': table['TableFCCode']?.toString() ?? '#CUST',
                  'TableIMG': tableImg,
                  'posX': posX,
                  'posY': posY,
                  'width': sizeX > 0 ? sizeX : 70.0,
                  'height': sizeY > 0 ? sizeY : 70.0,
                };
              }).toList();
            });
          }
        } else {
          log('Error: Invalid response format');
          log('Response body: $tableResponseBody');
        }
      } else {
        log('Error: Invalid response status code: ${tableResponse.status.code}');
      }
    } catch (e) {
      log('Error fetching table data: $e');
    }
  }

  void _prepareViewCaches() {
    final filteredPaymentMethods = getFilteredPaymentMethods();

    _gridViewCache = _buildGridView(filteredPaymentMethods);

    _positionViewCache = _buildPositionView(filteredPaymentMethods);
  }

  List<Map<String, dynamic>> getFilteredPaymentMethods() {
    if (searchQuery.isEmpty) {
      return paymentMethods;
    } else {
      return paymentMethods.where((method) {
        final tableName = method['name'].toString().toLowerCase();
        return tableName.contains(searchQuery.toLowerCase());
      }).toList();
    }
  }

  void onTableSelected(Map<String, dynamic> selectedTable) async {
    final CartController cartController = Get.find<CartController>();
    final tableFCCode = selectedTable['TableFCCode'] as String? ?? '#CUST';
    final tableId = selectedTable['TableID'];
    final tableName = selectedTable['name'];
    final tableCountOrder = selectedTable['TableCountOrder'] ?? 0;

    if (tableFCCode == '#NON') {
      storage.write('tableId', tableId);
      storage.write('tableName', tableName);
      storage.write('storeName', storeName);
      storage.write('zoneId', zoneId);
      storage.write('previousPage', 'select-table');

      cartController.clearCart();

      Get.toNamed('/main-menu', arguments: {
        'zoneId': zoneId,
        'tableName': tableName,
        'storeName': storeName,
        'tableId': tableId,
        'showBackButton': true,
      });
      return;
    }

    if (tableCountOrder > 0) {
      storage.write('tableId', tableId);
      storage.write('tableName', tableName);
      storage.write('storeName', storeName);
      storage.write('zoneId', zoneId);
      storage.write('previousPage', 'select-table');

      final CartController cartController = Get.find<CartController>();
      cartController.clearCart();

      Get.toNamed('/main-menu', arguments: {
        'zoneId': zoneId,
        'tableName': tableName,
        'storeName': storeName,
        'tableId': tableId,
        'showBackButton': true,
      });
      return;
    }

    if ((tableFCCode == '#CUST' || tableFCCode == '#ORDER') &&
        tableCountOrder == 0) {
      await Get.dialog(
        CustomerCountDialog(
          onSubmit: (customerCount, remark) async {
            try {
              final userData = GetStorage().read('userData');
              if (userData == null || userData['UserID'] == null) {
                Get.snackbar(
                  'error'.tr,
                  'user_not_found'.tr,
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              final userId = userData['UserID'];

              final customerOrderData = [
                {
                  "tableId": tableId,
                  "productId": tableFCCode == '#ORDER' ? 10 : 4,
                  "memId": userId,
                  "branchId": 1,
                  "remark": remark.isNotEmpty ? '+$remark' : '',
                  "addOrderAmt": 0.0,
                  "orderQTY": customerCount,
                }
              ];

              final response =
                  await _orderService.postOrderTable(customerOrderData);

              if (!response.status.isOk) {
                Get.snackbar(
                  'error'.tr,
                  'failed_to_submit_customer_count'.tr,
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              storage.write('tableId', tableId);
              storage.write('tableName', tableName);
              storage.write('storeName', storeName);
              storage.write('zoneId', zoneId);
              storage.write('previousPage', 'select-table');

              cartController.clearCart();

              Get.toNamed('/main-menu', arguments: {
                'zoneId': zoneId,
                'tableName': tableName,
                'storeName': storeName,
                'tableId': tableId,
                'showBackButton': true,
              });
            } catch (e) {
              print('Error submitting customer count: $e');
              Get.snackbar(
                'error'.tr,
                'failed_to_submit_customer_count'.tr,
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
          tableName: selectedTable['name'],
          dialogType: tableFCCode,
        ),
        barrierDismissible: false,
      );
    } else {
      storage.write('tableId', tableId);
      storage.write('tableName', tableName);
      storage.write('storeName', storeName);
      storage.write('zoneId', zoneId);
      storage.write('previousPage', 'select-table');

      final CartController cartController = Get.find<CartController>();
      cartController.clearCart();

      Get.toNamed('/main-menu', arguments: {
        'zoneId': zoneId,
        'tableName': tableName,
        'storeName': storeName,
        'tableId': tableId,
        'showBackButton': true,
      });
    }
  }

  Widget _buildGridView(List<Map<String, dynamic>> tables) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, mainAxisSpacing: 10.0, crossAxisSpacing: 10.0),
      itemCount: tables.length,
      padding: const EdgeInsets.all(16.0),
      itemBuilder: (context, index) {
        final method = tables[index];
        final String tableImg = method['TableIMG'] ?? '';

        String imagePath = '';
        if (tableImg.isNotEmpty && tableImg != 'NON') {
          imagePath = 'assets/images/$tableImg.png';
        } else {
          imagePath = 'assets/images/DEFAULT.png';
        }

        return PaymentMethodWidget(
          methodName: method['name'],
          tableCountOrder: method['TableCountOrder'],
          tablePrintBill: method['TablePrintBill'],
          onTap: () => onTableSelected(method),
          isSelected: false,
          imageName: imagePath,
        );
      },
    );
  }

  Widget _buildPositionView(List<Map<String, dynamic>> tables) {
    double maxX = 0;
    double maxY = 0;

    for (var method in tables) {
      final double x = method['posX'] ?? 0;
      final double y = method['posY'] ?? 0;
      final double width = method['width'] ?? 70.0;
      final double height = method['height'] ?? 70.0;

      if (x + width > maxX) maxX = x + width;
      if (y + height > maxY) maxY = y + height;
    }

    maxX += 150;
    maxY += 150;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: GestureDetector(
        onPanEnd: (details) {},
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: InteractiveViewer(
            boundaryMargin: const EdgeInsets.all(200.0),
            minScale: 0.2,
            maxScale: 5.0,
            constrained: false,
            panEnabled: true,
            alignPanAxis: false,
            scaleEnabled: true,
            transformationController: _transformationController,
            child: Container(
              width: maxX,
              height: maxY,
              color: Colors.white,
              child: Stack(
                children: [
                  ...tables.map((method) {
                    final double x = method['posX'] ?? 0;
                    final double y = method['posY'] ?? 0;
                    final double width = method['width'] ?? 70.0;
                    final double height = method['height'] ?? 70.0;
                    final int tableCountOrder = method['TableCountOrder'] ?? 0;
                    final int tablePrintBill = method['TablePrintBill'] ?? 0;
                    final String tableName = method['name'];
                    final String tableImg = method['TableIMG'] ?? '';

                    Border? tableBorder;
                    if (tableCountOrder > 0 && tablePrintBill == 3) {
                      tableBorder = Border.all(color: Colors.red, width: 2);
                    } else if (tableCountOrder > 0 && tablePrintBill == 2) {
                      tableBorder =
                          Border.all(color: AppColors.blue.shade100, width: 2);
                    } else if (tableCountOrder > 0 && tablePrintBill == 1) {
                      tableBorder = Border.all(color: Colors.orange, width: 2);
                    } else if (tableCountOrder > 0) {
                      tableBorder = Border.all(color: Colors.blue, width: 2);
                    }

                    return Positioned(
                      left: x,
                      top: y,
                      child: Container(
                        width: width,
                        height: height,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: tableBorder,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => onTableSelected(method),
                            child: _buildIntegratedTable(
                                tableImg, tableName, tableCountOrder > 0),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntegratedTable(
      String tableImg, String tableName, bool hasOrder) {
    String imagePath;
    if (tableImg.isEmpty || tableImg == 'NON') {
      imagePath = 'assets/images/DEFAULT.png';
    } else {
      imagePath = 'assets/images/$tableImg.png';
    }

    TextStyle textStyle = const TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );

    List<String> textLines = [];
    if (tableName.contains('>')) {
      textLines = tableName.split('>');
    } else {
      textLines = [tableName];
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Builder(
          builder: (context) {
            try {
              return Image.asset(
                imagePath,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
              );
            } catch (e) {
              return Icon(
                Icons.table_restaurant,
                color: hasOrder ? Colors.white : Colors.black,
                size: 48,
              );
            }
          },
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: textLines
              .map((line) => Text(
                    line,
                    style: textStyle,
                    textAlign: TextAlign.center,
                  ))
              .toList(),
        ),
      ],
    );
  }

  void _toggleDisplayMode() {
    setState(() {
      isPositionMode = !isPositionMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (searchQuery.isNotEmpty) {
      _prepareViewCaches();
    }

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        // backgroundColor: const Color(0xFFF5F5F5),
        appBar: CustomAppBar(
          title: 'select_table'.tr,
          showBackButton: showBackButton ?? true,
          onBackPressed: () {
            final tableData = storage.read('tableData');
            final previousPage = storage.read('previousPage');
            if (previousPage == 'select-table') {
              Get.offNamed('/select-store', arguments: {
                'tableData': tableData,
                'storeName': storeName,
                'zoneId': zoneId,
                'showBackButton': true,
              });
            } else {
              Get.back();
            }
          },
        ),
        body: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: SearchTextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                          _prepareViewCaches();
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ElevatedButton.icon(
                      onPressed: _toggleDisplayMode,
                      icon: Icon(
                        isPositionMode ? Icons.grid_view : Icons.map,
                        color: Colors.white,
                        size: 20,
                      ),
                      label: Text(
                        isPositionMode ? 'list_view'.tr : 'map_view'.tr,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navi,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.navi))
                  : Center(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: isPositionMode
                            ? _positionViewCache
                            : _gridViewCache,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    // dispose TransformationController
    _transformationController.dispose();
    super.dispose();
  }
}
