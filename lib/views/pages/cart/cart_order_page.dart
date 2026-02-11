import 'dart:developer';

import 'package:app_staff_order_khaothong_hill/controllers/checkout_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/counter_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/order_table_controller.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_detail_models.dart';
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:app_staff_order_khaothong_hill/utils/price_formatter.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/menu/remarks/order_detail_page.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/popups/member_info_popup.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/custom_elevated_button_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/card/summary_item_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/menuitem/order_item_widget.dart';
import 'package:get_storage/get_storage.dart';
import 'package:collection/collection.dart';

class CartOrderPage extends StatelessWidget {
  final storage = GetStorage();
  final OrderService _orderService = Get.find<OrderService>();
  final ConfigController configController = Get.put(ConfigController());
  final OrdertableDetailController controller =
      Get.put(OrdertableDetailController());
  final CheckoutController checkoutController =
      Get.put(CheckoutController(Get.find()));
  final CartController cartController = Get.find<CartController>();

  CartOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();
    int _tableCount = GetStorage().read('tableCount');
    String getSelectedOptionsDescription(List<MenuOption>? selectedOptions) {
      if (selectedOptions == null || selectedOptions.isEmpty) {
        return '';
      }

      final groupedOptions =
          selectedOptions.groupListsBy((option) => option.catRemarkName);

      return groupedOptions.entries.map((entry) {
        final catRemarkName = entry.key;
        final sortedOptions = entry.value.toList()
          ..sort((a, b) => a.id.compareTo(b.id));
        final optionDescriptions =
            sortedOptions.map((option) => option.description).join(', ');
        return '$catRemarkName: $optionDescriptions';
      }).join(' +');
    }

    Future<void> handleCheckout(
        CartController cartController, int _tableCount) async {
      try {
        final storage = GetStorage();
        final tableId = storage.read('tableId');
        final tableName = storage.read('tableName');
        final userId = GetStorage().read('userData')['UserID'];
        final userData = GetStorage().read('userData');
        final tableData =
            cartController.getUniqueItemsWithOptions().map((itemData) {
          final item = itemData['item'];
          final selectedOption = itemData['selectedOption'];
          final quantity =
              cartController.getQuantityForItemAndOption(item, selectedOption);
          String remark =
              cartController.getRemarksForItemAndOption(item, selectedOption);
          double addOrderAmt = 0;
          if (selectedOption != null) {
            for (var option in selectedOption) {
              addOrderAmt += option.price;
            }
          }
          // if (selectedOption != null && selectedOption.isNotEmpty) {
          //   String optionsDescription =
          //       getSelectedOptionsDescription(selectedOption);
          //   optionsDescription = optionsDescription
          //       .split('+')
          //       .expand((option) {
          //         option = option.trim();
          //         if (option.contains(':')) {
          //           option = option.split(':').last.trim();
          //         }
          //         return option.split(',').map((part) => part.trim());
          //       })
          //       .where((option) => option.isNotEmpty)
          //       .join(', ');

          //   if (remark.isEmpty) {
          //     remark = optionsDescription;
          //   } else {
          //     remark = '$remark, $optionsDescription';
          //   }
          // }
          // if (remark.isNotEmpty) {
          //   remark = '+' + remark.replaceAll(',', ' +');
          // }
          if (selectedOption != null && selectedOption.isNotEmpty) {
            String optionsDescription =
                getSelectedOptionsDescription(selectedOption);
            optionsDescription = optionsDescription
                .split('+')
                .expand((option) {
                  option = option.trim();
                  if (option.contains(':')) {
                    option = option.split(':').last.trim();
                  }
                  return option.split(',').map((part) => part.trim());
                })
                .where((option) => option.isNotEmpty)
                .join(', ');

            if (remark.isEmpty) {
              remark = '+${optionsDescription.replaceAll(', ', ' +')}';
            } else {
              remark =
                  '$remark | +${optionsDescription.replaceAll(', ', ' +')}';
            }
          }

          if (remark.isNotEmpty) {
            remark = '+${remark.replaceAll('|,', ' |').replaceAll(',', ' +')}';
          }
          return {
            "tableId": tableId,
            "productId": item.id,
            "memId": userId,
            "branchId": 1,
            "remark": remark,
            "addOrderAmt": addOrderAmt.toDouble(),
            "orderQTY": quantity,
          };
        }).toList();

        cartController.isLoading.value = true;
        if (_tableCount > 1) {
          if (cartController.cartItems.isEmpty) {
            cartController.isLoading.value = false;
            Get.snackbar(
              'warning'.tr,
              'warning_notorder'.tr,
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            return;
          }

          final configData = configController.config['data'] as List<dynamic>?;
          final stPrintConfig = configData?.firstWhere(
            (config) => config['CF_Name'] == 'ST_Print',
            orElse: () => {'CF_Value': 'N'},
          );
          final stPrintValue = stPrintConfig?['CF_Value'] ?? 'N';
          log(stPrintValue);

          final itemsForPrinting = cartController.cartItems.map((item) {
            final index = cartController.cartItems.indexOf(item);
            return {
              'name': item.name,
              'quantity': cartController.cartQuantities[index],
              'price': cartController.cartPrices[index],
              'remark': cartController.cartRemarks[index],
            };
          }).toList();
          log('tableData $tableData');

          final response = await _orderService.postOrderTable(tableData);
          if (response.isOk) {
            final ordertableDetailController =
                Get.find<OrdertableDetailController>();
            if (stPrintValue == 'B') {
              const branchId = '1';
              const flagLang = 'TH';
              final memID = userId.toString();
              final createBy = userData['UserName'] as String;

              try {
                final printResponse = await _orderService
                    .printOrder(
                  tableId: tableId.toString(),
                  branchId: branchId,
                  flagLang: flagLang,
                  memID: memID,
                  createBy: createBy,
                )
                    .timeout(const Duration(seconds: 10), onTimeout: () {
                  log('Print request timed out');
                  return Future.value(null);
                });
              } catch (e) {
                log('Error during printing: $e');

                Get.snackbar(
                  'print_error'.tr,
                  'print_error_continue'.tr,
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                );
              }
            }

            cartController.cartItems.clear();
            cartController.cartQuantities.clear();
            cartController.cartOptions.clear();
            cartController.cartPrices.clear();
            cartController.cartRemarks.clear();

            final counterController = Get.find<CounterController>();
            counterController.resetAllCounts();

            await ordertableDetailController.fetchOrderItemsOne();

            if (stPrintValue == 'F') {
              final itemsToPrint =
                  ordertableDetailController.getItemsWithFlagSendOne();
              await cartController.printNewOrderItems(
                  itemsToPrint, tableId.toString(), tableName.toString());
            }

            await ordertableDetailController.fetchOrderItems();
            ordertableDetailController.updateTotalOrderQty();
            cartController.isLoading.value = false;
            Get.snackbar(
              'succeed'.tr,
              'done_suscess'.tr,
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.green,
              colorText: Colors.white,
              duration: const Duration(seconds: 2),
            );

            await Future.delayed(const Duration(seconds: 2));
            Get.back();
          } else {
            cartController.isLoading.value = false;
            Get.snackbar(
              'error'.tr,
              'order_placement_failed'.tr,
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          cartController.isLoading.value = false;
          Get.toNamed('/select-payment', arguments: {
            'orderItems': tableData,
            'totalPrice': cartController.total.toString()
          });
        }
      } catch (error) {
        cartController.isLoading.value = false;
        print('Error in Checkout $error');
      }
    }

    return Stack(
      children: [
        Column(
          children: [
            Expanded(
                child: Obx(
              () => cartController.cartItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            size: 50,
                            color: Colors.grey,
                          ),
                          Text(
                            'no_items_in_the_cart'.tr,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount:
                          cartController.getUniqueItemsWithOptions().length,
                      itemBuilder: (context, index) {
                        final item = cartController
                            .getUniqueItemsWithOptions()[index]['item'];
                        final selectedOption =
                            cartController.getUniqueItemsWithOptions()[index]
                                ['selectedOption'];
                        final quantity = cartController
                            .getQuantityForItemAndOption(item, selectedOption);
                        final price = cartController.getPriceForItemAndOption(
                            item, selectedOption);

                        if (quantity > 0) {
                          int totalQuantity = 0;
                          double totalPrice = 0;
                          String latestRemarks = '';

                          for (int i = 0;
                              i < cartController.cartItems.length;
                              i++) {
                            if (cartController.cartItems[i].name == item.name &&
                                getSelectedOptionsDescription(
                                        cartController.cartOptions[i]) ==
                                    getSelectedOptionsDescription(
                                        selectedOption)) {
                              totalQuantity += cartController.cartQuantities[i];
                              if (totalPrice == 0) {
                                totalPrice = cartController.cartPrices[i];
                              }
                              if (cartController.cartRemarks[i].isNotEmpty) {
                                latestRemarks = cartController.cartRemarks[i];
                              }
                            }
                          }

                          bool isDuplicate = false;
                          for (int i = 0; i < index; i++) {
                            final prevItem = cartController
                                .getUniqueItemsWithOptions()[i]['item'];
                            final prevSelectedOptions =
                                cartController.getUniqueItemsWithOptions()[i]
                                    ['selectedOption'];
                            if (prevItem.name == item.name &&
                                getSelectedOptionsDescription(
                                        prevSelectedOptions) ==
                                    getSelectedOptionsDescription(
                                        selectedOption)) {
                              isDuplicate = true;
                              break;
                            }
                          }

                          if (!isDuplicate) {
                            return OrderItem(
                              imagePath: item.imageUrl,
                              title: '${item.name}',
                              quantity: totalQuantity,
                              price: totalPrice,
                              onEdit: () {
                                final quantity =
                                    cartController.getQuantityForItemAndOption(
                                        item, selectedOption);
                                final remarks =
                                    cartController.getRemarksForItemAndOption(
                                        item, selectedOption);
                                final showOptions = selectedOption != null &&
                                    selectedOption.isNotEmpty;

                                List<Map<String, Object>> selectedOptionIds =
                                    [];
                                if (selectedOption != null) {
                                  selectedOptionIds =
                                      (selectedOption as List<MenuOption>)
                                          .map((option) => {
                                                'catRemarkId':
                                                    option.catRemarkId,
                                                'catRemarkName':
                                                    option.catRemarkName,
                                                'id': option.id,
                                                'description':
                                                    option.description,
                                                'price': option.price
                                              })
                                          .toList();
                                }

                                Get.to(
                                  () => OrderDetailPage(
                                    item: item,
                                    initialQuantity: quantity,
                                    initialRemarks: remarks,
                                    showOptions: showOptions,
                                    imageUrl: item.imageUrl,
                                    initialSelectedOptionIds: selectedOptionIds,
                                  ),
                                )?.then((result) {
                                  if (result != null) {
                                    try {
                                      cartController.removeFromCart(
                                          item, selectedOption);
                                    } catch (error) {
                                      print('Error in removeFromCart: $error');
                                    }

                                    List<Map<String, Object>>?
                                        selectedOptionMaps =
                                        result['selectedOptions'];
                                    List<MenuOption>? selectedOptions =
                                        selectedOptionMaps?.map((optionMap) {
                                      MenuOption option =
                                          optionMap['option'] as MenuOption;
                                      return option;
                                    }).toList();

                                    cartController.addToCart(
                                      item,
                                      result['quantity'],
                                      selectedOption: selectedOptions,
                                      totalPrice: result['totalPrice'],
                                      remarks: result['remarks'],
                                    );
                                  }
                                });
                              },
                              onDelete: () {
                                cartController.clearQuantityAfterRemove(item);
                                cartController.removeFromCart(
                                    item, selectedOption);
                              },
                              cartController: cartController,
                              index: index,
                              remarks: latestRemarks,
                              description:
                                  getSelectedOptionsDescription(selectedOption),
                            );
                          }
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),
            )),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      if (_tableCount == 1)
                        Builder(
                          builder: (context) {
                            final configData = configController.config['data']
                                as List<dynamic>?;
                            final serviceChargeEnabled = configData?.firstWhere(
                                    (config) =>
                                        config['CF_Name'] ==
                                        "ST_FlagUI_Service",
                                    orElse: () =>
                                        {'CF_Value': 'N'})['CF_Value'] ==
                                'Y';
                            final vatEnabled = configData?.firstWhere(
                                    (config) =>
                                        config['CF_Name'] == "ST_FlagUI_Vat",
                                    orElse: () =>
                                        {'CF_Value': 'N'})['CF_Value'] ==
                                'Y';
                            return Column(
                              children: [
                                Obx(() => SummaryItem(
                                      title: 'subtotal'.tr,
                                      value: PriceFormatter.format(
                                          cartController.subtotal),
                                    )),
                                if (serviceChargeEnabled)
                                  Obx(() => SummaryItem(
                                        title: '${'serviceCharge'.tr} 5%',
                                        value: PriceFormatter.format(
                                            cartController.subtotal * 0.05),
                                      )),
                                Obx(() {
                                  double amountBeforeVat =
                                      cartController.subtotal;
                                  if (serviceChargeEnabled) {
                                    amountBeforeVat +=
                                        cartController.subtotal * 0.05;
                                  }
                                  return SummaryItem(
                                    title: 'amountbeforevat'.tr,
                                    value:
                                        PriceFormatter.format(amountBeforeVat),
                                  );
                                }),
                                if (vatEnabled)
                                  Obx(() {
                                    double amountBeforeVat =
                                        cartController.subtotal;
                                    if (serviceChargeEnabled) {
                                      amountBeforeVat +=
                                          cartController.subtotal * 0.05;
                                    }
                                    return SummaryItem(
                                      title: '${'vat'.tr} 7%',
                                      value: PriceFormatter.format(
                                          amountBeforeVat * 0.07),
                                    );
                                  }),
                                Obx(() {
                                  double amountBeforeRounding =
                                      cartController.subtotal;
                                  if (serviceChargeEnabled) {
                                    amountBeforeRounding +=
                                        cartController.subtotal * 0.05;
                                  }
                                  if (vatEnabled) {
                                    amountBeforeRounding +=
                                        amountBeforeRounding * 0.07;
                                  }
                                  double roundedTotal =
                                      (amountBeforeRounding / 1).ceil() * 1.0;
                                  double rounding =
                                      roundedTotal - amountBeforeRounding;
                                  return SummaryItem(
                                    title: 'rounding'.tr,
                                    value: PriceFormatter.format(rounding),
                                  );
                                }),
                                Obx(() {
                                  double total = cartController.subtotal;
                                  if (serviceChargeEnabled) {
                                    total += cartController.subtotal * 0.05;
                                  }
                                  if (vatEnabled) {
                                    total += total * 0.07;
                                  }
                                  double roundedTotal =
                                      (total / 1).ceil() * 1.0;
                                  return SummaryItem(
                                    title: 'total'.tr,
                                    value: PriceFormatter.format(roundedTotal),
                                    isTotal: true,
                                  );
                                }),
                              ],
                            );
                          },
                        )
                      else
                        Obx(() => SummaryItem(
                              title: 'total'.tr,
                              value: PriceFormatter.format(
                                  cartController.subtotal),
                              isTotal: true,
                            )),
                    ],
                  ),
                ),
                if (_tableCount == 1)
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
                              trailing: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 200),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        controller
                                                .tempMemberInfo.value.isNotEmpty
                                            ? controller.tempMemberInfo.value
                                            : controller.memberInfo.value,
                                        style: TextStyle(
                                          color: controller.tempMemberInfo.value
                                                      .isNotEmpty ||
                                                  controller.memberInfo.value
                                                      .isNotEmpty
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
                                      initialValue: controller
                                              .tempMemberInfo.value.isNotEmpty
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
                      ),
                    );
                  }),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        width: double.infinity,
                        child: CustomElevatedButton(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10.0),
                            topRight: Radius.circular(10.0),
                            bottomLeft: Radius.zero,
                            bottomRight: Radius.zero,
                          ),
                          text: _tableCount > 1 ? 'done'.tr : 'checkout'.tr,
                          onPressed: () =>
                              handleCheckout(cartController, _tableCount),
                        ),
                      ),
                    ),
                    if (_tableCount == 1) const SizedBox(width: 5),
                    if (_tableCount == 1)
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
                              final subtotal = cartController.subtotal;
                              if (subtotal <= 0) {
                                Get.snackbar(
                                  'error'.tr,
                                  'Invalid subtotal amount',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              final tableId = storage.read('tableId');
                              final orderItems = checkoutController
                                  .prepareOrderItemsForPrinting();
                              if (orderItems.isEmpty) {
                                Get.snackbar(
                                  'error'.tr,
                                  'No items in the cart',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }

                              final configData = configController.config['data']
                                  as List<dynamic>?;
                              final serviceChargeEnabled =
                                  configData?.firstWhere(
                                          (config) =>
                                              config['CF_Name'] ==
                                              "ST_FlagUI_Service",
                                          orElse: () =>
                                              {'CF_Value': 'N'})['CF_Value'] ==
                                      'Y';
                              final vatEnabled = configData?.firstWhere(
                                      (config) =>
                                          config['CF_Name'] == "ST_FlagUI_Vat",
                                      orElse: () =>
                                          {'CF_Value': 'N'})['CF_Value'] ==
                                  'Y';

                              double serviceCharge = 0.0;
                              double amountBFVAT = subtotal;
                              double vat = 0.0;

                              if (serviceChargeEnabled) {
                                serviceCharge = subtotal * 0.05;
                                amountBFVAT += serviceCharge;
                              }

                              if (vatEnabled) {
                                vat = amountBFVAT * 0.07;
                              }

                              final totalSales = amountBFVAT + vat;
                              final roundedTotal =
                                  (totalSales / 1).ceil() * 1.0;
                              final rounding = roundedTotal - totalSales;
                              final totalAmount = totalSales;
                              await checkoutController.printReceipt(
                                  totalAmount,
                                  subtotal,
                                  tableId,
                                  orderItems,
                                  '0',
                                  '',
                                  0.00,
                                  0.00,
                                  false,
                                  isFromCartPage: true,
                                  serviceCharge: serviceCharge,
                                  amountBFVAT: amountBFVAT,
                                  vat: vat,
                                  rounding: rounding);
                            },
                          ),
                        ),
                      ),
                  ],
                )
              ],
            ),
          ],
        ),
        Obx(
          () => cartController.isLoading.value
              ? Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.navi),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
