import 'package:app_staff_order_khaothong_hill/utils/price_formatter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomCard extends StatelessWidget {
  final String orderNo;
  final String date;
  final String orderByName;
  final double amount;
  final String status;
  final String? statusId;

  const CustomCard({
    Key? key,
    required this.orderNo,
    required this.date,
    required this.orderByName,
    required this.amount,
    required this.status,
    this.statusId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    Color borderColor;
    String statusName;

    switch (statusId) {
      case '0':
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        borderColor = Colors.blue.shade700;
        statusName = 'waittng_order'.tr;
        break;
      case '1':
        backgroundColor = Colors.yellow.shade100;
        textColor = Colors.yellow.shade900;
        borderColor = Colors.yellow.shade700;
        statusName = 'prepare_order'.tr;
        break;
      case '2':
        backgroundColor = Colors.purple.shade100;
        textColor = Colors.purple.shade900;
        borderColor = Colors.purple.shade700;
        statusName = 'waiting_receive'.tr;
        break;

      case '3':
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        borderColor = Colors.green.shade700;
        statusName = 'succeed'.tr;
        break;

      case '4':
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade900;
        borderColor = Colors.red.shade700;
        statusName = 'cancel'.tr;
        break;
      default:
        backgroundColor = Colors.grey.shade100;
        textColor = Colors.grey.shade800;
        borderColor = Colors.grey.shade400;
        statusName = status;
    }

    return Container(
      margin: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: IntrinsicHeight(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${'order_no'.tr} : ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text('$orderNo',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                    ],
                  ),
                  Text(
                    date,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Text('${'order_by'.tr} : $orderByName',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('฿${PriceFormatter.format(amount)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10.0, vertical: 2.0),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      border: Border.all(color: borderColor, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusName,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
