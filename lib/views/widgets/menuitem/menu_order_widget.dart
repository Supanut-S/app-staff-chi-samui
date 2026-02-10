import 'package:ThanvasuCafe_StaffOrder/controllers/language_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/models/menu_detail_models.dart';
import 'package:ThanvasuCafe_StaffOrder/services/menu_order.dart';
import 'package:ThanvasuCafe_StaffOrder/utils/price_formatter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/cart_order_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/counter_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/models/menu_order_models.dart';
import 'package:ThanvasuCafe_StaffOrder/views/pages/menu/remarks/order_detail_page.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/button/quantity_button_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';

class OrderTabWidget extends StatelessWidget {
  final String? category;
  final List<MenuItem> items;
  final CounterController controller;
  final Function(int) onChangeSelectedIndex;

  OrderTabWidget({
    Key? key,
    this.category,
    required this.items,
    required this.controller,
    required this.onChangeSelectedIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CounterController(items.length), tag: category);
    final LanguageController languageController =
        Get.find<LanguageController>();
    Get.put(MenuOrderService());

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return Column(
          children: [
            Container(
              margin: const EdgeInsets.all(8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: item.imageUrl.isNotEmpty
                          ? Image.network(
                              item.imageUrl,
                              width: 100,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  'assets/images/thanvasu_logo.png',
                                  width: 100,
                                  height: 80,
                                  fit: BoxFit.cover,
                                );
                              },
                            )
                          : Image.asset(
                              'assets/images/thanvasu_logo.png',
                              width: 100,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              languageController.isThaiLanguage()
                                  ? item.nameTH ?? item.name
                                  : item.nameEN ?? item.name,
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              "฿${PriceFormatter.format(double.parse(item.price))}",
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GetBuilder<CartController>(
                      builder: (cartController) {
                        final int totalQuantity =
                            cartController.getTotalQuantityForItem(item);
                        return Row(
                          children: [
                            QuantityButton(
                              icon: Icons.remove,
                              iconSize: 40.0,
                              onPressed: () {
                                if (item.requiresRemarks && totalQuantity > 0) {
                                  onChangeSelectedIndex(1);
                                } else {
                                  if (totalQuantity > 0) {
                                    controller.decrement(index, items.length);
                                    cartController.addToCart(
                                        item, controller.itemCounts[index]);
                                    if (controller.itemCounts[index] == 0) {
                                      cartController
                                          .removeFromCartGeneral(item);
                                    }
                                  }
                                }
                              },
                              hasDecoration: true,
                              backgroundColor:
                                  ThanvasuCafe_StaffOrderColors.orange.shade50,
                              iconColor: Colors.white,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text('$totalQuantity',
                                  style: const TextStyle(fontSize: 25)),
                            ),
                            QuantityButton(
                              icon: Icons.add,
                              iconSize: 40.0,
                              onPressed: () async {
                                final productId = item.id;
                                final orderService =
                                    Get.find<MenuOrderService>();
                                final response = await orderService
                                    .getOrderRemark(productId);
                                final responseData = response.body;
                                if (response.statusCode == 200 &&
                                    responseData['data'] != null &&
                                    responseData['data'].isNotEmpty) {
                                  final result =
                                      await Get.to(() => OrderDetailPage(
                                            item: item,
                                            imageUrl: item.imageUrl,
                                          ));
                                  if (result != null) {
                                    int quantity = result['quantity'];
                                    List<Map<String, Object>>?
                                        selectedOptionMaps =
                                        result['selectedOptions'];
                                    List<MenuOption>? selectedOptions =
                                        selectedOptionMaps?.map((optionMap) {
                                      MenuOption option =
                                          optionMap['option'] as MenuOption;
                                      return option;
                                    }).toList();
                                    double totalPrice = result['totalPrice'];
                                    cartController.addToCart(
                                      item,
                                      quantity,
                                      selectedOption: selectedOptions,
                                      totalPrice: totalPrice,
                                      remarks: result['remarks'],
                                    );

                                    controller.itemCounts[index] = quantity;
                                  }
                                } else {
                                  if (totalQuantity == 0) {
                                    cartController.addToCart(item, 1);
                                  } else {
                                    cartController.addToCart(
                                        item, totalQuantity + 1);
                                  }
                                  controller.increment(index, items.length);
                                }
                              },
                              hasDecoration: true,
                              backgroundColor:
                                  ThanvasuCafe_StaffOrderColors.orange.shade50,
                              iconColor: Colors.white,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (index != items.length - 1)
              Padding(
                padding: const EdgeInsets.only(right: 15, left: 15),
                child:
                    Divider(height: 1, thickness: 1, color: Colors.grey[300]),
              )
          ],
        );
      },
    );
  }
}
