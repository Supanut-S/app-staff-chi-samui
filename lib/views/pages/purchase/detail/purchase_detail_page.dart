import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/item_list_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/order_status_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/product_menu_controller.dart';

import 'package:app_staff_order_khaothong_hill/utils/price_formatter.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/controllers/purchase_detail_controller.dart';
import 'package:intl/intl.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/appbar/appbar_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/custom_elevated_button_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/card/summary_item_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/menuitem/order_item_widget.dart';

class PurchaseDetailPage extends StatelessWidget {
  final String orderNo;
  final String orderByName;
  final String status;
  final String? statusId;
  final DateTime orderDate;

  PurchaseDetailPage({
    required this.orderNo,
    required this.orderByName,
    required this.orderDate,
    required this.status,
    this.statusId,
  });

  @override
  Widget build(BuildContext context) {
    final PurchaseController purchaseController = Get.put(PurchaseController());
    final CartController cartController = Get.find<CartController>();
    final OrderStatusController orderStatusController =
        Get.put(OrderStatusController());
    purchaseController.fetchOrderDetails(int.parse(orderNo));
    final ItemlistController itemlistController = Get.put(ItemlistController());
    final MenuOrderController menuOrderController =
        Get.put(MenuOrderController());
    final ConfigController configController = Get.put(ConfigController());
    final String formattedDate =
        DateFormat('dd MMM yyyy, HH:mm').format(orderDate);

    return Scaffold(
      appBar: CustomAppBar(
        onBackPressed: () {
          Get.back();
          Get.find<ItemlistController>().fetchOrdersFromAPI();
        },
      ),
      body: Obx(() {
        if (purchaseController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.navi),
          );
        } else {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${'order_no'.tr} : ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            Text(orderNo,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green)),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '${'order_by'.tr} : ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            Text(orderByName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                )),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${'days'.tr} : ',
                              style: const TextStyle(
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              DateFormat('dd MMM yyyy').format(orderDate),
                              style: const TextStyle(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '${'times'.tr} : ',
                              style: const TextStyle(fontSize: 10),
                            ),
                            Text(
                              DateFormat('HH:mm').format(orderDate),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: purchaseController.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = purchaseController.cartItems[index];
                    final quantity = purchaseController.cartQuantities[index];
                    String imagePath = item.imageUrl;

                    String remarks = '';
                    String description = '';

                    if (item.remark.contains('\n')) {
                      final parts = item.remark.split('\n');
                      remarks = parts[0].trim();
                      description = parts[1].trim();
                    } else {
                      remarks = item.remark;
                    }
                    return OrderItem(
                      imagePath: imagePath,
                      title: item.name,
                      quantity: quantity,
                      price: double.parse(item.price),
                      showEditIcon: false,
                      showDeleteIcon: false,
                      cartController: cartController,
                      index: index,
                      remarks: remarks,
                      description: description,
                      onImageError: (exception, stackTrace) {
                        return 'assets/images/thanvasu_logo.png';
                      },
                    );
                  },
                ),
              ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        SummaryItem(
                          title: 'subtotal'.tr,
                          value: PriceFormatter.format(
                              purchaseController.subtotal),
                        ),
                        SummaryItem(
                          title: '${'serviceCharge'.tr} 10%',
                          value: PriceFormatter.format(
                              purchaseController.serviceCharge.value),
                        ),
                        SummaryItem(
                          title: '${'tax'.tr} 7%',
                          value: PriceFormatter.format(
                              purchaseController.total -
                                  purchaseController.subtotal),
                        ),
                        SummaryItem(
                          title: 'rounding'.tr,
                          value: PriceFormatter.format(
                              purchaseController.rounding.value),
                        ),
                        SummaryItem(
                          title: 'total'.tr,
                          value:
                              PriceFormatter.format(purchaseController.total),
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                  Obx(() {
                    final configData =
                        configController.config['data'] as List<dynamic>?;
                    final showShipping = configData?.firstWhereOrNull(
                            (config) =>
                                config['CF_Name'] ==
                                "ST_FlagUI_MemberPoint")?['CF_Value'] ==
                        'Y';
                    final showCoupon = configData?.firstWhereOrNull((config) =>
                            config['CF_Name'] ==
                            "ST_FlagUI_Coupon")?['CF_Value'] ==
                        'Y';

                    return Card(
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero),
                      elevation: 0,
                      child: Column(
                        children: [
                          if (showShipping)
                            ListTile(
                              title: Text(
                                'shipping'.tr,
                                style: const TextStyle(color: Colors.black),
                              ),
                              trailing: const Text(
                                '',
                                style: TextStyle(
                                    color: Colors.black, fontSize: 12),
                              ),
                            ),
                          if (showShipping && showCoupon) const Divider(),
                          if (showCoupon)
                            ListTile(
                              title: Text(
                                'coupon'.tr,
                                style: const TextStyle(color: Colors.black),
                              ),
                              trailing: const Text(
                                '',
                                style: TextStyle(
                                    color: Colors.black, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  Obx(() {
                    final configData =
                        configController.config['data'] as List<dynamic>?;
                    final showCancelButton = configData?.firstWhereOrNull(
                            (config) =>
                                config['CF_Name'] ==
                                "ST_FlagUI_Void")?['CF_Value'] ==
                        'Y';
                    return showCancelButton && statusId == '0'
                        ? SizedBox(
                            width: 200,
                            child: ElevatedButton(
                              onPressed: () {
                                orderStatusController.updateOrderStatus(
                                    orderNo,
                                    '-1',
                                    '$orderNo${purchaseController.total.toStringAsFixed(0)}');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade800,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              child: Text(
                                'cancel_order'.tr,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          )
                        : const SizedBox.shrink();
                  }),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 75,
                    child: CustomElevatedButton(
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(15.0),
                          topRight: Radius.circular(15.0),
                          bottomLeft: Radius.zero,
                          bottomRight: Radius.zero),
                      text: statusId == null
                          ? status.toString()
                          : statusId == '0'
                              ? 'accept_order'.tr
                              : statusId == '1'
                                  ? 'prepare_order_succeed'.tr
                                  : statusId == '2'
                                      ? 'recieved_order_succeed'.tr
                                      : statusId == '3'
                                          ? 'succeed_order'.tr
                                          : statusId == '4'
                                              ? 'cancel_order'.tr
                                              : status.toString(),
                      onPressed: () async {
                        if (statusId == '0') {
                          orderStatusController.updateOrderStatus(
                            orderNo,
                            '1',
                          );
                        } else if (statusId == '1') {
                          orderStatusController.updateOrderStatus(
                            orderNo,
                            '2',
                          );
                        } else if (statusId == '2') {
                          orderStatusController.updateOrderStatus(
                            orderNo,
                            '3',
                          );
                        }
                      },
                    ),
                  )
                ],
              ),
            ],
          );
        }
      }),
    );
  }
}
