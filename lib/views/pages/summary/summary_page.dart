import 'package:ThanvasuCafe_StaffOrder/controllers/item_list_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/report_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/calenda/date_rangs_picker_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/card/info_card_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/menuitem/image_text_item_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/table/table_widget.dart';

import 'package:intl/intl.dart';

class SummaryPage extends StatefulWidget {
  final String storeName;
  final String? tableName;

  const SummaryPage({Key? key, required this.storeName, this.tableName})
      : super(key: key);

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  final ReportController reportController = Get.put(ReportController());
  final ItemlistController itemlistController = Get.put(ItemlistController());
  DateTime? startDate;
  DateTime? endDate;
  final List<String> tableHeaders = ['menu_order'.tr, 'unit'.tr, 'sales'.tr];

  @override
  void initState() {
    super.initState();
    itemlistController.fetchOrdersFromAPI();
    reportController.fetchReportData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      reportController.clearData();
    });
  }

  void _clearDates() {
    setState(() {
      startDate = null;
      endDate = null;
    });
    reportController.fetchReportData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (itemlistController.isLoading.value ||
              reportController.isLoading.value) {
            return const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: CircularProgressIndicator(),
                )
              ],
            );
          } else {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ImageTextItemWidget(
                      imagePath: 'assets/images/thanvasu_logo.png',
                      title: widget.storeName.toString(),
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 15),
                    Text(
                        'วันที่: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}'),
                    const SizedBox(height: 5),
                    InfoCardWidget(
                      labelLeft: 'today_total_orders'.tr,
                      valueLeft:
                          '${itemlistController.itemData.length}', // Total orders for all statuses
                      labelRight: 'today_total_sales'.tr,
                      valueRight:
                          '฿${itemlistController.itemData.fold(0.0, (sum, item) => sum + (item['amount'] as double)).toStringAsFixed(2)}', // Total sales for all statuses
                    ),
                    // InfoCardWidget(
                    //   labelLeft: 'today_total_orders'.tr,
                    //   valueLeft:
                    //       '${itemlistController.itemData.where((item) => item['statusId'] == '3').length}',
                    //   labelRight: 'today_total_sales'.tr,
                    //   valueRight:
                    //       '฿${itemlistController.itemData.where((item) => item['statusId'] == '3').fold(0.0, (sum, item) => sum + (item['amount'] as double)).toStringAsFixed(2)}',
                    // ),
                    const SizedBox(height: 15),
                    Text('report_summary'.tr),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 30,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.0),
                                  border:
                                      Border.all(color: Colors.grey.shade300),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12.0),
                                child: DropdownButton<int>(
                                  value:
                                      reportController.selectedReportType.value,
                                  onChanged: (int? newValue) {
                                    reportController
                                        .updateSelectedReportType(newValue!);
                                  },
                                  underline: const SizedBox.shrink(),
                                  items: [
                                    // DropdownMenuItem(
                                    //   value: 1,
                                    //   child: Text('report_by_store'.tr,
                                    //       style: TextStyle(fontSize: 14.0)),
                                    // ),
                                    DropdownMenuItem(
                                        value: 2,
                                        child: Text(
                                            'report_by_product_category'.tr,
                                            style: const TextStyle(
                                                fontSize: 14.0))),
                                    DropdownMenuItem(
                                        value: 3,
                                        child: Text('report_by_product'.tr,
                                            style: const TextStyle(
                                                fontSize: 14.0))),
                                    DropdownMenuItem(
                                        value: 5,
                                        child: Text(
                                            'report_by_payment_machine'.tr,
                                            style: const TextStyle(
                                                fontSize: 14.0))),
                                    DropdownMenuItem(
                                        value: 6,
                                        child: Text(
                                            'report_by_payment_methode'.tr,
                                            style: const TextStyle(
                                                fontSize: 14.0))),
                                    DropdownMenuItem(
                                        value: 8,
                                        child: Text('overview_of_the_store'.tr,
                                            style: const TextStyle(
                                                fontSize: 14.0))),
                                    DropdownMenuItem(
                                        value: 9,
                                        child: Text('report_by_day'.tr,
                                            style: const TextStyle(
                                                fontSize: 14.0))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          CustomDateRangePicker(
                            initialStartDate: reportController.startDate.value,
                            initialEndDate: reportController.endDate.value,
                            onDateRangeSelected: (start, end) {
                              reportController.updateStartDate(start);
                              reportController.updateEndDate(end);
                            },
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(
                                width: 110,
                                height: 30,
                                child: ElevatedButton(
                                  onPressed: () {
                                    reportController.clearData();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        ThanvasuCafe_StaffOrderColors
                                            .orange.shade100,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                  child: Text(
                                    'clear_data'.tr,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.black),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 110,
                                height: 30,
                                child: ElevatedButton(
                                  onPressed: () {
                                    reportController.fetchReportData();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        ThanvasuCafe_StaffOrderColors
                                            .orange.shade100,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                  child: Text('search_data'.tr,
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.black)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          CustomTableWidget(
                            data: reportController.reportData
                                .map((item) => {
                                      'date': item['LableName'],
                                      'orders': item['LableUnit'] ?? 0,
                                      'sales': item['LableSales'] ?? 0,
                                    })
                                .toList(),
                            headers: tableHeaders,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        }),
      ),
    );
  }
}
