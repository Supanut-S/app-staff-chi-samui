import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/checkout_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/appbar/appbar_widget.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/button/custom_elevated_button_widget.dart';
import 'package:app_staff_order_khaothong_hill/utils/price_formatter.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CheckOutPage extends StatefulWidget {
  final String paymentMethod;
  final double totalAmount;

  const CheckOutPage({
    Key? key,
    required this.paymentMethod,
    required this.totalAmount,
  }) : super(key: key);

  @override
  State<CheckOutPage> createState() => _CheckOutPageState();
}

class _CheckOutPageState extends State<CheckOutPage> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _amountController = TextEditingController();
  final CartController _cartController = Get.find<CartController>();
  late final CheckoutController _checkoutController;

  @override
  void initState() {
    super.initState();
    _checkoutController = Get.put(CheckoutController(_cartController));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String get formattedTotalAmount => PriceFormatter.format(widget.totalAmount);

  String get formattedChangeAmount {
    if (_amountController.text.isEmpty) return '฿0.00';
    double receivedAmount = double.tryParse(_amountController.text) ?? 0;
    double changeAmount = receivedAmount - widget.totalAmount;
    return '฿${PriceFormatter.format(changeAmount)}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _focusNode.unfocus(),
      child: Stack(
        children: [
          Scaffold(
            appBar: CustomAppBar(
              title: 'payment_by'.tr + '${widget.paymentMethod}',
            ),
            body: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('total'.tr,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 16)),
                      Text('฿$formattedTotalAmount',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 20)),
                    ],
                  ),
                ),
                if (widget.paymentMethod != 'payment_bank'.tr &&
                    widget.paymentMethod != 'payment_credit'.tr) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 20.0, bottom: 10.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('amount_received'.tr,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 20)),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 40,
                            child: TextField(
                              focusNode: _focusNode,
                              controller: _amountController,
                              onChanged: (value) => setState(() {}),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9]')),
                              ],
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: 'input_amount'.tr,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide(
                                      color: Colors.grey[300]!, width: 1.0),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Divider(color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('amount_to_be_changed'.tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 20)),
                              Text(
                                formattedChangeAmount,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 22),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else
                  Expanded(child: Container()),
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
                    text: 'confirm_received'.tr,
                    onPressed: () {
                      String desc = widget.paymentMethod == 'monney'.tr
                          ? 'CASH'
                          : widget.paymentMethod == 'payment_bank'.tr
                              ? 'QR'
                              : widget.paymentMethod == 'coupon_money'.tr
                                  ? 'COUPON'
                                  : widget.paymentMethod == 'payment_credit'.tr
                                      ? 'Credit Card'
                                      : 'CASH';
                      int payTypeId = widget.paymentMethod == 'monney'.tr
                          ? 1
                          : widget.paymentMethod == 'payment_bank'.tr
                              ? 5
                              : widget.paymentMethod == 'coupon_money'.tr
                                  ? 5
                                  : widget.paymentMethod == 'payment_credit'.tr
                                      ? 2
                                      : 1;

                      if (widget.paymentMethod == 'monney'.tr ||
                          widget.paymentMethod == 'coupon_money'.tr) {
                        double receivedAmount =
                            double.parse(_amountController.text);
                        double remainingAmount =
                            receivedAmount - widget.totalAmount;
                        if (remainingAmount >= 0) {
                          _checkoutController.handleConfirmReceived(
                              widget.totalAmount,
                              payTypeId,
                              desc,
                              widget.paymentMethod,
                              receivedAmount,
                              double.parse(formattedChangeAmount.substring(1)));
                        } else {
                          Get.snackbar(
                            'error'.tr,
                            'error_amount'.tr,
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      } else {
                        _checkoutController.handleConfirmReceived(
                          widget.totalAmount,
                          payTypeId,
                          desc,
                          widget.paymentMethod,
                          null,
                          null,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Obx(
            () => _checkoutController.isLoading
                ? Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(
                        child:
                            CircularProgressIndicator(color: AppColors.navi)),
                  )
                : Container(),
          ),
        ],
      ),
    );
  }
}
