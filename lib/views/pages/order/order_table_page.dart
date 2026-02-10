import 'package:app_staff_order_khaothong_hill/controllers/checkout_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/order_table_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/custom_elevated_button_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/popups/member_info_popup.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

class OrdertableDetailPage extends StatefulWidget {
  const OrdertableDetailPage({super.key});

  @override
  State<OrdertableDetailPage> createState() => _OrdertableDetailPageState();
}

class _OrdertableDetailPageState extends State<OrdertableDetailPage> {
  final OrdertableDetailController controller =
      Get.put(OrdertableDetailController());
  final NumberFormat priceFormat = NumberFormat('#,##0.00', 'th_TH');
  final ConfigController configController = Get.put(ConfigController());
  final CheckoutController checkoutController =
      Get.put(CheckoutController(Get.find()));
  final storage = GetStorage();

  String _formatTotalPrice() {
    return priceFormat.format(_calculateTotalPrice());
  }

  double _calculateTotalPrice() {
    double totalPrice = 0;
    for (var item in controller.orderItems) {
      final orderQty = item['OrderQTY'] ?? 0;
      final productPrice = item['ProducrPrice'] ?? 0;
      totalPrice += (orderQty is num ? orderQty : 0) *
          (productPrice is num ? productPrice : 0);
    }
    return totalPrice;
  }

  @override
  void initState() {
    super.initState();
    controller.fetchOrderItems();
    controller.fetchOrderHeaderData();
  }

  List<Map<String, dynamic>> _prepareOrderItemsForPrinting() {
    return controller.orderItems.map((item) {
      return {
        'name': item['ProductName'] ?? '',
        'quantity': item['OrderQTY'] ?? 0,
        'price': item['ProducrPrice'] ?? 0,
        'remark': '',
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchOrderItems();
          await controller.fetchOrderHeaderData();
        },
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.navi));
          }
          final orderHeaderData = controller.orderHeaderData;
          final serviceCharge =
              (orderHeaderData['ServiceCharge'] as num?)?.toDouble() ?? 0.0;
          final amountBFVAT =
              (orderHeaderData['AmountBFVAT'] as num?)?.toDouble() ?? 0.0;
          final vat = (orderHeaderData['VAT'] as num?)?.toDouble() ?? 0.0;
          final totalSales =
              (orderHeaderData['TotalSales'] as num?)?.toDouble() ?? 0.0;
          final roundedTotal = (totalSales / 1).ceil().toDouble();
          final rounding = roundedTotal - totalSales;
          final total = totalSales + rounding;
          final orderAmount =
              (orderHeaderData['OrderAmount'] as num?)?.toDouble() ?? 0.0;

          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      automaticallyImplyLeading: false,
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'menu_order'.tr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 50,
                            child: Text(
                              'unit'.tr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 80,
                            child: Text(
                              'subtotal'.tr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      pinned: true,
                      backgroundColor: AppColors.light.shade50,
                      elevation: 0,
                    ),
                    if (controller.orderItems.isNotEmpty)
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = controller.orderItems[index];

                            return _buildOrderItem(
                              item['ProductName'] ?? '',
                              (item['OrderQTY'] ?? 0).toString(),
                              (item['ProducrPrice'] ?? 0).toString(),
                            );
                          },
                          childCount: controller.orderItems.length,
                        ),
                      )
                    else
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            "none_orders".tr,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildTotalRow('subtotal'.tr, '', orderAmount.toString()),
                    const SizedBox(height: 8),
                    _buildTotalRow('${'serviceCharge'.tr} 10%', '',
                        serviceCharge.toString()),
                    const SizedBox(height: 8),
                    _buildTotalRow('${'amountbeforevat'.tr} 7%', '',
                        amountBFVAT.toString()),
                    const SizedBox(height: 8),
                    _buildTotalRow(
                        '${'vat'.tr} 7%'.tr, '', priceFormat.format(vat)),
                    const SizedBox(height: 8),
                    _buildTotalRow(
                        'rounding'.tr, '', priceFormat.format(rounding)),
                    const SizedBox(height: 8),
                    _buildTotalRow('total'.tr, priceFormat.format(total)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              Card(
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero),
                elevation: 0,
                child: Obx(() {
                  final configData =
                      configController.config['data'] as List<dynamic>?;
                  final showShipping = configData?.firstWhereOrNull((config) =>
                          config['CF_Name'] ==
                          "ST_FlagUI_MemberPoint")?['CF_Value'] ==
                      'Y';
                  final showCoupon = configData?.firstWhereOrNull((config) =>
                          config['CF_Name'] ==
                          "ST_FlagUI_Coupon")?['CF_Value'] ==
                      'Y';

                  return Column(
                    children: [
                      if (showShipping)
                        ListTile(
                          title: Text(
                            'shipping'.tr,
                            style: const TextStyle(color: Colors.black),
                          ),
                          trailing: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 200),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    controller.tempMemberInfo.value.isNotEmpty
                                        ? controller.tempMemberInfo.value
                                        : controller.memberInfo.value,
                                    style: TextStyle(
                                      color: controller.tempMemberInfo.value
                                                  .isNotEmpty ||
                                              controller
                                                  .memberInfo.value.isNotEmpty
                                          ? Colors.black
                                          : Colors.grey,
                                      fontSize: 16,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.navigate_next),
                              ],
                            ),
                          ),
                          onTap: () async {
                            final result = await Get.dialog(
                              MemberInfoPopup(
                                  initialValue:
                                      controller.tempMemberInfo.value.isNotEmpty
                                          ? controller.tempMemberInfo.value
                                          : controller.memberInfo.value),
                              barrierDismissible: false,
                            );
                            if (result != null) {
                              controller.setTempMemberInfo(result);
                            }
                          },
                        ),
                      if (showShipping && showCoupon) const Divider(),
                      if (showCoupon)
                        ListTile(
                          title: Text(
                            'coupon'.tr,
                            style: const TextStyle(color: Colors.black),
                          ),
                          trailing: const Icon(Icons.navigate_next),
                          onTap: () {},
                        ),
                    ],
                  );
                }),
              ),
              Obx(() {
                final configData =
                    configController.config['data'] as List<dynamic>?;
                final showCheckoutButton = configData?.firstWhereOrNull(
                        (config) =>
                            config['CF_Name'] ==
                            "ST_FlagUI_Checkbill")?['CF_Value'] ==
                    'Y';

                return showCheckoutButton
                    ? Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: CustomElevatedButton(
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(10.0),
                                  bottomRight: Radius.zero,
                                ),
                                text: 'checkout'.tr,
                                onPressed: () {
                                  Get.toNamed('/select-payment', arguments: {
                                    'totalPrice': total.toString(),
                                    'orderItems':
                                        _prepareOrderItemsForPrinting(),
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: CustomElevatedButton(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(10.0),
                                  bottomLeft: Radius.zero,
                                ),
                                text: 'print_bill'.tr,
                                onPressed: () async {
                                  final totalAmount = _calculateTotalPrice();
                                  final tableId = storage.read('tableId');
                                  final orderItems =
                                      _prepareOrderItemsForPrinting();

                                  await checkoutController.printReceipt(
                                      totalAmount,
                                      totalAmount,
                                      tableId,
                                      orderItems,
                                      '0',
                                      '',
                                      0.00,
                                      0.00,
                                      false);
                                },
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink();
              }),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildOrderItem(String name, String quantity, String price) {
    final orderQty = int.tryParse(quantity) ?? 0;
    final productPrice = double.tryParse(price) ?? 0.0;
    final totalPrice = orderQty * productPrice;

    final parts = name.split('|');
    final mainName = parts[0].trim();
    final additionalInfo = parts.length > 1 ? parts[1].trim() : '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mainName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                if (additionalInfo.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, top: 4.0),
                    child: Text(additionalInfo),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 50,
            child: Text(
              quantity,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 80,
            child: Text(
              priceFormat.format(totalPrice),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String? total, [String? subtotal]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        if (total != null)
          Text(
            total,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        if (subtotal != null)
          Text(
            priceFormat.format(double.tryParse(subtotal) ?? 0.0),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
      ],
    );
  }
}
