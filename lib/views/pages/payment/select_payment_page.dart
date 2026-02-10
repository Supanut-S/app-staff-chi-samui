import 'package:app_staff_order_khaothong_hill/controllers/checkout_controller.dart';
import 'package:app_staff_order_khaothong_hill/utils/price_formatter.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/payment/check_out_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/appbar/appbar_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/button_payment_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/custom_elevated_button_widget.dart';
import 'package:get_storage/get_storage.dart';

class SelectPaymentPage extends StatefulWidget {
  @override
  _PaymentSelectWidgetState createState() => _PaymentSelectWidgetState();
}

class _PaymentSelectWidgetState extends State<SelectPaymentPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final CheckoutController checkoutController;
  final CartController cartController = Get.find<CartController>();
  String? selectedPaymentMethod;
  final storage = GetStorage();
  late int _tableCount;

  List<Map<String, dynamic>> paymentMethods = [
    {'name': 'coupon_money'.tr, 'image': 'assets/images/coupon.png'},
    {'name': 'monney'.tr, 'image': 'assets/images/money.png'},
    {'name': 'payment_bank'.tr, 'image': 'assets/images/payment_bank.png'},
    {'name': 'payment_credit'.tr, 'image': 'assets/images/credit.png'},
  ];

  @override
  void initState() {
    super.initState();
    checkoutController = Get.put(CheckoutController(cartController));
    _tableCount = storage.read('tableCount');
    final args = Get.arguments as Map<String, dynamic>;
    final orderItems = args['orderItems'] as List<Map<String, dynamic>>;
    checkoutController.setOrderItems(orderItems);
  }

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find<CartController>();
    final String totalPrice = Get.arguments is Map<String, dynamic>
        ? Get.arguments['totalPrice'] ?? ''
        : '';

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('total'.tr, style: TextStyle(fontWeight: FontWeight.w500)),
                if (_tableCount > 1)
                  Text(
                    '฿${PriceFormatter.format(totalPrice)}',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                  )
                else
                  Obx(() => Text(
                        '฿${PriceFormatter.format(cartController.total)}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 20),
                      )),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20.0, bottom: 10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('select_payment_method'.tr,
                  style: TextStyle(fontWeight: FontWeight.w500)),
            ),
          ),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemCount: paymentMethods.length,
              itemBuilder: (context, index) {
                final method = paymentMethods[index];
                return PaymentMethodWidget(
                  imageName: method['image'],
                  methodName: method['name'],
                  onTap: () {
                    setState(() {
                      selectedPaymentMethod = method['name'];
                    });
                  },
                  isSelected: selectedPaymentMethod == method['name'],
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            height: 75,
            child: CustomElevatedButton(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15.0),
                topRight: Radius.circular(15.0),
                bottomLeft: Radius.zero,
                bottomRight: Radius.zero,
              ),
              text: 'confirm_checkout'.tr,
              onPressed: () {
                if (selectedPaymentMethod != null) {
                  if (_tableCount > 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckOutPage(
                          paymentMethod: selectedPaymentMethod!,
                          totalAmount: double.parse(totalPrice),
                        ),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckOutPage(
                          paymentMethod: selectedPaymentMethod!,
                          totalAmount: cartController.total,
                        ),
                      ),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
