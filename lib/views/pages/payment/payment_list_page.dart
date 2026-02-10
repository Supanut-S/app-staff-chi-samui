import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:app_staff_order_khaothong_hill/controllers/item_list_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/purchase/detail/purchase_detail_page.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/card/payment_card_widget.dart';

class PaymentPageList extends StatelessWidget {
  final ItemlistController itemlistController = Get.put(ItemlistController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          List<Map<String, dynamic>> filteredData = itemlistController.itemData
              .where((item) => item['statusId'] == '-1')
              .toList();

          if (filteredData.isEmpty) {
            return Center(
              child: Text('none_orders'.tr),
            );
          }

          return ListView.builder(
            itemCount: filteredData.length,
            itemBuilder: (context, index) {
              var item = filteredData[index];
              return InkWell(
                onTap: () {
                  DateTime orderDate =
                      DateFormat('dd MMM yyyy').parse(item['date']);
                  Get.to(() => PurchaseDetailPage(
                        orderNo: item['orderNo'],
                        orderByName: item['orderType'],
                        orderDate: orderDate,
                        status: item['status'],
                      ));
                },
                child: CustomCard(
                  orderNo: item['orderNo'],
                  date: item['date'],
                  orderByName: item['orderType'],
                  amount: (item['amount'] as num).toDouble(),
                  status: item['status'],
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
