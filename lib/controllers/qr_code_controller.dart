import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:app_staff_order_khaothong_hill/services/config_service.dart';
import 'package:app_staff_order_khaothong_hill/services/rest_service.dart';
import 'package:app_staff_order_khaothong_hill/utils/image_processor.dart';
import 'package:app_staff_order_khaothong_hill/utils/receipt_Image_generator_qrcode.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;

class QRCodeController extends GetxController {
  final OrderService orderService = Get.find<OrderService>();
  final ConfigService _configService = Get.put(ConfigService());
  final RestService _restService = Get.find<RestService>();
  final qrCodeData = ''.obs;
  final isLoading = true.obs;
  final isPrintingQR = false.obs;
  final storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchQRCodeData();
  }

  Future<void> fetchQRCodeData() async {
    isLoading.value = true;
    final tableId = storage.read('tableId');
    final branchId = 1;
    final memId = 0;
    final orderSubId = -1;

    final response = await orderService.getQrHeader(
      tableId,
      branchId,
      memId,
      orderSubId,
    );

    if (response.statusCode == 200) {
      final responseData = response.body;
      if (responseData is Map<String, dynamic>) {
        final data = responseData['data'];
        if (data is Map<String, dynamic>) {
          final orderUrl = data['orderUrl'];
          updateQRCodeData(orderUrl);
        }
      }
    } else {
      print('Failed to fetch QR code data');
      qrCodeData.value = '';
    }

    isLoading.value = false;
  }

  void updateQRCodeData(String data) {
    qrCodeData.value = data;
  }

  Future<void> generateQRCode() async {
    isLoading.value = true;
    final tableId = storage.read('tableId');
    final branchId = 1;

    try {
      final response = await orderService.postQrorder(
        branchId: branchId,
        tableId: tableId,
        creditCustId: 0,
        disCountType: 0,
        discountPer: 0,
        disCountAmt: 0,
        tax: 0,
        serviceCharge: 0,
        printBillFlag: 0,
        remark: '',
        strMemSearch: '',
        printBillBy: '',
      );

      if (response.statusCode == 201) {
        await fetchQRCodeData();
      } else {
        print('Failed to generate QR code');
      }
    } catch (e) {
      print('Error generating QR code: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> printQRCode() async {
    if (qrCodeData.value.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'no_qr_code_to_print'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isPrintingQR.value = true;

    try {
      final configResponse = await _configService.getConfig(3);
      if (!configResponse.isOk) {
        throw Exception('Failed to get printer configuration');
      }

      final configData = configResponse.body['data'] as List<dynamic>;
      final ipCheckerConfig = configData.firstWhere(
        (config) => config['CF_Name'] == 'IPReceipt',
        orElse: () => null,
      );

      if (ipCheckerConfig == null) {
        throw Exception('Printer IP configuration not found');
      }

      final printerIp = ipCheckerConfig['CF_Value'];
      print('qr printerIp $printerIp');

      final restInfoResponse = await _restService.getRestInfo();
      final restResponse = await _restService.getRest(1);

      if (!restInfoResponse.isOk || !restResponse.isOk) {
        throw Exception('Failed to get restaurant information');
      }

      final restInfo = restInfoResponse.body['data'];
      final restData = restResponse.body['data'];

      final tableId = storage.read('tableId')?.toString() ?? '';
      final tableName = storage.read('tableName')?.toString() ?? '';
      final userData = GetStorage().read('userData');
      final staffName = userData['UserName'] as String? ?? '';

      final qrReceiptImage = await QRReceiptImageGenerator.createQRReceiptImage(
        qrCodeData.value,
        tableId,
        tableName,
        staffName,
        DateTime.now(),
        restData['RestNameTH'] ?? '',
      );

      final ByteData? byteData =
          await qrReceiptImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to convert QR receipt image to bytes');
      }
      final Uint8List imageBytes = byteData.buffer.asUint8List();

      const PaperSize paper = PaperSize.mm80;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);

      final PosPrintResult res = await printer.connect(printerIp, port: 9100);

      if (res == PosPrintResult.success) {
        try {
          final logoUrl = restInfo['RestImgUrl_Logo'];
          if (logoUrl != null && logoUrl.isNotEmpty) {
            await _printLogo(printer, logoUrl, paper);
          }

          await _printReceiptContent(printer, imageBytes);

          printer.feed(3);
          await _printWithRetry(printer, () {
            printer.cut();
          });

          Get.snackbar(
            'success'.tr,
            'qr_code_printed_successfully'.tr,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        } catch (e) {
          print('Error during QR code printing: $e');
          Get.snackbar(
            'error'.tr,
            'error_during_printing'.tr + ': $e',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        } finally {
          printer.disconnect();
        }
      } else {
        Get.snackbar(
          'error'.tr,
          'failed_to_connect_to_printer'.tr + ': ${res.msg}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error printing QR code: $e');
      Get.snackbar(
        'error'.tr,
        'error_printing_qr_code'.tr + ': $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isPrintingQR.value = false;
    }
  }

  Future<void> _printReceiptContent(
      NetworkPrinter printer, Uint8List imageBytes) async {
    final img.Image? image = img.decodeImage(imageBytes);
    if (image != null) {
      await _printWithRetry(printer, () => printer.image(image));
    }
  }

  Future<bool> _printWithRetry(NetworkPrinter printer, Function printFunction,
      {int maxRetries = 3}) async {
    int retries = 0;
    while (retries < maxRetries) {
      try {
        await printFunction();
        return true;
      } catch (e) {
        print('Printing error: $e. Retrying...');
        retries++;
        if (retries >= maxRetries) {
          print('Failed to execute function after $maxRetries attempts');
          return false;
        }
        await Future.delayed(Duration(seconds: 1));
      }
    }
    return false;
  }

  Future<void> _printLogo(
      NetworkPrinter printer, String logoUrl, PaperSize paper) async {
    try {
      final logoResponse = await http.get(Uri.parse(logoUrl));
      if (logoResponse.statusCode == 200) {
        final Uint8List logoBytes = logoResponse.bodyBytes;
        final img.Image? logoImage = img.decodeImage(logoBytes);
        if (logoImage != null) {
          final img.Image croppedLogo =
              ImageProcessor.cropWhiteSpace(logoImage);
          final img.Image resizedLogo =
              img.copyResize(croppedLogo, width: paper.width ~/ 3);
          await _printWithRetry(printer, () => printer.image(resizedLogo));
          printer.feed(1);
        }
      }
    } catch (e) {
      print('Error printing logo: $e');
    }
  }
}
