import 'package:app_staff_order_khaothong_hill/controllers/qr_code_controller.dart';
import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:barcode_widget/barcode_widget.dart';

class QRCodePage extends StatelessWidget {
  final QRCodeController controller = Get.put(QRCodeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'generate_qr_code'.tr,
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.peach,
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchQRCodeData(),
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height - 200,
            child: Center(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return CircularProgressIndicator(color: AppColors.navi);
                } else if (controller.qrCodeData.value.isEmpty) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'no_qr_code_data'.tr,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => controller.generateQRCode(),
                        child: Text('generate_qr'.tr),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: AppColors.peach,
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.peach,
                            width: 5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: BarcodeWidget(
                          barcode: Barcode.qrCode(),
                          data: controller.qrCodeData.value,
                          width: 200,
                          height: 200,
                        ),
                      ),
                      SizedBox(height: 30),
                      Text('scan_qr_code'.tr),
                      SizedBox(height: 30),
                      Obx(() => ElevatedButton.icon(
                            onPressed: controller.isPrintingQR.value
                                ? null
                                : () => controller.printQRCode(),
                            icon: controller.isPrintingQR.value
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Icon(Icons.print),
                            label: Text(controller.isPrintingQR.value
                                ? 'printing'.tr
                                : 'print_qr_code'.tr),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: AppColors.peach,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 30, vertical: 15),
                            ),
                          )),
                      SizedBox(height: 20),
                    ],
                  );
                }
              }),
            ),
          ),
        ),
      ),
    );
  }
}
