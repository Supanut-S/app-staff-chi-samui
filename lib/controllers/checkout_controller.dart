import 'dart:math';
import 'dart:typed_data';
import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/counter_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/order_table_controller.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_detail_models.dart';
import 'package:app_staff_order_khaothong_hill/services/config_service.dart';
import 'package:app_staff_order_khaothong_hill/services/order_service.dart';
import 'package:app_staff_order_khaothong_hill/services/payment_service.dart';
import 'package:app_staff_order_khaothong_hill/services/rest_service.dart';
import 'package:app_staff_order_khaothong_hill/utils/image_processor.dart';
import 'package:app_staff_order_khaothong_hill/utils/receipt_image_generator_bill.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:collection/collection.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;

class CheckoutController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final PaymentService _paymentService = Get.find<PaymentService>();
  final RestService _restService = Get.find<RestService>();
  final OrdertableDetailController orderTableController =
      Get.find<OrdertableDetailController>();
  List<Map<String, dynamic>> prepareOrderItemsForPrinting() {
    return cartController.cartItems.map((item) {
      final index = cartController.cartItems.indexOf(item);
      return {
        'name':
            '${item.name}${cartController.cartRemarks[index].isNotEmpty ? ' | ${cartController.cartRemarks[index]}' : ''}',
        'quantity': cartController.cartQuantities[index],
        'price': cartController.cartPrices[index],
        'remark': cartController.cartRemarks[index],
      };
    }).toList();
  }

  final CartController cartController;
  final storage = GetStorage();
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  late List<Map<String, dynamic>> orderItems;
  CheckoutController(this.cartController);
  final ConfigService _configService = Get.put(ConfigService());
  final ConfigController configController = Get.put(ConfigController());
  Map<String, dynamic>? _cachedOrderHeaderData;
  double parseDouble(String value) {
    return double.parse(value.replaceAll(',', ''));
  }

  double safeGetDouble(dynamic data, String key, {double defaultValue = 0.0}) {
    if (data == null || !data.containsKey(key) || data[key] == null) {
      return defaultValue;
    }
    return parseDouble(data[key].toString());
  }

  void setOrderItems(List<Map<String, dynamic>> items) {
    orderItems = items;
  }

  Future<void> handleConfirmReceived(
    double totalAmount,
    int payTypeId,
    String desc1,
    String paymentMethod,
    double? receivedAmount,
    double? changeAmount,
  ) async {
    _isLoading.value = true;
    final tableId = storage.read('tableId');
    final userId = GetStorage().read('userData')['UserID'];
    final configData = configController.config['data'] as List<dynamic>?;
    final stPrintConfig = configData?.firstWhere(
      (config) => config['CF_Name'] == 'ST_Print',
      orElse: () => {'CF_Value': 'N'},
    );
    final setRoutepage = configData?.firstWhere(
      (config) => config['CF_Name'] == 'ST_Home_AfterCheckbill',
      orElse: () => {'CF_Value': 'MLP'},
    );
    print('setRoutepage $setRoutepage');

    final serviceChargeEnabled = configData?.firstWhere(
            (config) => config['CF_Name'] == "ST_FlagUI_Service",
            orElse: () => {'CF_Value': 'N'})['CF_Value'] ==
        'Y';
    final vatEnabled = configData?.firstWhere(
            (config) => config['CF_Name'] == "ST_FlagUI_Vat",
            orElse: () => {'CF_Value': 'N'})['CF_Value'] ==
        'Y';

    double serviceChargeAmount = 0;
    double vatAmount = 0;
    double subtotal = cartController.subtotal;

    if (serviceChargeEnabled) {
      serviceChargeAmount = subtotal * 0.05;
    }

    double amountBeforeVat = subtotal + serviceChargeAmount;

    if (vatEnabled) {
      vatAmount = amountBeforeVat * 0.07;
    }
    final totalSales = amountBeforeVat + vatAmount;
    final roundedTotal = (totalSales / 1).ceil() * 1.0;
    final rounding = roundedTotal - totalSales;

    await orderTableController.updateMemberInfo();
    final stPrintValue = stPrintConfig?['CF_Value'] ?? 'N';
    final orderHeaderResponse =
        await _orderService.getOrderHeader(tableId, 1, userId, -1);
    if (orderHeaderResponse.isOk &&
        orderHeaderResponse.body['data'] is List &&
        orderHeaderResponse.body['data'].isNotEmpty) {
      _cachedOrderHeaderData = orderHeaderResponse.body['data'][0];
    } else {
      print('Error: Order header data is empty or in unexpected format');
      print('Response body: ${orderHeaderResponse.body}');
    }

    if (GetStorage().read('tableCount') <= 1) {
      final tableData = cartController.cartItems.map((item) {
        final index = cartController.cartItems.indexOf(item);
        final quantity = cartController.cartQuantities[index];
        String remark = cartController.cartRemarks[index];
        final selectedOptions = cartController.cartOptions[index];

        double addOrderAmt = 0;
        if (selectedOptions != null) {
          for (var option in selectedOptions) {
            addOrderAmt += option.price;
          }
        }

        String getSelectedOptionsDescription(
            List<MenuOption>? selectedOptions) {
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

        if (selectedOptions != null && selectedOptions.isNotEmpty) {
          final optionsDescription =
              getSelectedOptionsDescription(selectedOptions);

          if (remark.isEmpty) {
            remark = "\n +$optionsDescription";
          } else {
            remark = '+$remark | \n +$optionsDescription';
          }
        } else {
          if (remark.isNotEmpty) {
            remark = '+$remark';
          }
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

      final postResponse = await _orderService.postOrderTable(tableData);

      if (postResponse.isOk) {
        int branchId = 1;
        int memId = userId;
        int payAmount = totalAmount.toInt();
        int disCount = 0;
        double serviceCharge = serviceChargeAmount.toDouble();
        double vat = vatAmount.toDouble();
        int paymentCustId = 0;
        String remark = '';
        int memCardId = 0;
        int groupRestId = 1;
        int restId = 1;
        int couponCode = 0;
        int creditTermDays = 0;
        int ponO = 0;
        String salesName = '';
        int flagCustShipAddr = 0;
        int shppingAddr = 0;
        int orderSubId = -1;
        final checkbillResponse = await _orderService.getCheckbill(
          branchId,
          tableId,
          memId,
          payAmount,
          disCount,
          serviceCharge,
          vat,
          paymentCustId,
          remark,
          memCardId,
          groupRestId,
          restId,
          couponCode,
          creditTermDays,
          ponO,
          salesName,
          flagCustShipAddr,
          shppingAddr,
          orderSubId,
        );

        if (checkbillResponse.isOk) {
          final trnId = checkbillResponse.body['data'];
          if (stPrintValue == 'F') {
            await printReceipt(
                totalAmount,
                subtotal,
                tableId,
                prepareOrderItemsForPrinting(),
                trnId,
                paymentMethod,
                receivedAmount,
                changeAmount,
                true,
                isFromCartPage: true,
                serviceCharge: serviceCharge,
                amountBFVAT: subtotal,
                vat: vat,
                rounding: rounding);
          }

          final paymentData = {
            "trnId": trnId,
            "seqNo": 1,
            "payAmount": totalAmount.toInt(),
            "payTypeId": payTypeId.toInt(),
            "desc1": desc1.toString(),
            "desc2": "",
            "desc3": "",
            "payRemark": "",
            "createBy": userId.toString()
          };

          try {
            final paymentResponse =
                await _paymentService.postPayment(paymentData);
            _cachedOrderHeaderData = null;

            if (paymentResponse.isOk) {
              Get.snackbar(
                'succeed'.tr,
                'payment_successful'.tr,
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
              _isLoading.value = false;
              orderTableController.clearShippingInfo();
              final ordertableDetailController =
                  Get.find<OrdertableDetailController>();
              ordertableDetailController.clearOrderDetails();

              Future.delayed(Duration(seconds: 1), () {
                if (setRoutepage?['CF_Value'] == 'Home') {
                  Get.offAllNamed('/select-store');
                } else if (setRoutepage?['CF_Value'] == 'IN') {
                  Get.offAllNamed('/select-table', arguments: {
                    'zoneId': storage.read('zoneId'),
                    'storeName': storage.read('storeName'),
                  });
                  Get.offAllNamed('/main-menu', arguments: {
                    'zoneId': storage.read('zoneId'),
                    'tableName': storage.read('tableName'),
                    'storeName': storage.read('storeName'),
                    'tableId': tableId,
                    'showBackButton': storage.read('showBackButton') ?? true,
                    'previousPage': storage.read('previousPage'),
                  });
                }
                final cartController = Get.find<CartController>();
                cartController.cartItems.clear();
                cartController.cartQuantities.clear();
                cartController.cartOptions.clear();
                cartController.cartPrices.clear();
                cartController.cartRemarks.clear();

                final counterController = Get.find<CounterController>();
                counterController.resetAllCounts();
              });
            } else {
              Get.snackbar(
                'error'.tr,
                'payment_error'.tr,
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              Future.delayed(Duration(seconds: 2), () {
                Get.until((route) => Get.currentRoute == '/main-menu');
              });
            }
          } catch (error) {
            Get.snackbar(
              'error'.tr,
              'no_response_data_from_stored_procedure'.tr,
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );

            print('Error: $error');
            Future.delayed(Duration(seconds: 2), () {
              Get.until((route) => Get.currentRoute == '/main-menu');
            });
          } finally {
            _isLoading.value = false;
            orderTableController.clearShippingInfo();
          }
        } else {
          Get.snackbar(
            'error'.tr,
            'failed_to_get_checkbill'.tr,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          Future.delayed(Duration(seconds: 2), () {
            Get.until((route) => Get.currentRoute == '/main-menu');
          });
        }
      } else {
        Get.snackbar(
          'error'.tr,
          'failed_to_post_order_table'.tr,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    } else {
      final vat = (_cachedOrderHeaderData!['VAT'] as num).toDouble();
      final serviceCharge =
          (_cachedOrderHeaderData!['ServiceCharge'] as num).toDouble();
      final discount = (_cachedOrderHeaderData!['Discount'] as num).toDouble();
      int branchId = 1;
      int memId = userId;
      int payAmount = totalAmount.toInt();
      double vatInt = vat.toDouble();
      double serviceChargeInt = serviceCharge.toDouble();
      int discountInt = discount.toInt();
      int paymentCustId = 1;
      String remark = '';
      int memCardId = 1;
      int groupRestId = 1;
      int restId = 1;
      int couponCode = 0;
      int creditTermDays = 0;
      int ponO = 0;
      String salesName = '';
      int flagCustShipAddr = 0;
      int shppingAddr = 0;
      int orderSubId = -1;
      final checkbillResponse = await _orderService.getCheckbill(
        branchId,
        tableId,
        memId,
        payAmount,
        discountInt,
        serviceChargeInt,
        vatInt,
        paymentCustId,
        remark,
        memCardId,
        groupRestId,
        restId,
        couponCode,
        creditTermDays,
        ponO,
        salesName,
        flagCustShipAddr,
        shppingAddr,
        orderSubId,
      );

      if (checkbillResponse.isOk) {
        final trnId = checkbillResponse.body['data'];
        if (stPrintValue == 'F') {
          await printReceipt(totalAmount, subtotal, tableId, orderItems, trnId,
              paymentMethod, receivedAmount, changeAmount, true);
        }

        final paymentData = {
          "trnId": trnId,
          "seqNo": 1,
          "payAmount": totalAmount.toInt(),
          "payTypeId": payTypeId.toInt(),
          "desc1": desc1.toString(),
          "desc2": "",
          "desc3": "",
          "payRemark": "",
          "createBy": userId.toString()
        };

        try {
          final paymentResponse =
              await _paymentService.postPayment(paymentData);
          _cachedOrderHeaderData = null;

          if (paymentResponse.isOk) {
            final ordertableDetailController =
                Get.find<OrdertableDetailController>();
            Get.snackbar(
              'succeed'.tr,
              'payment_successful'.tr,
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            final counterController = Get.find<CounterController>();
            counterController.resetAllCounts();
            await ordertableDetailController.fetchOrderItems();
            ordertableDetailController.updateTotalOrderQty();

            orderTableController.clearShippingInfo();

            ordertableDetailController.clearOrderDetails();

            Future.delayed(Duration(seconds: 1), () {
              if (setRoutepage?['CF_Value'] == 'Home') {
                Get.offAllNamed('/select-store');
              } else if (setRoutepage?['CF_Value'] == 'IN') {
                Get.offAllNamed('/select-table', arguments: {
                  'zoneId': storage.read('zoneId'),
                  'storeName': storage.read('storeName'),
                });
                Get.offAllNamed('/main-menu', arguments: {
                  'zoneId': storage.read('zoneId'),
                  'tableName': storage.read('tableName'),
                  'storeName': storage.read('storeName'),
                  'tableId': tableId,
                  'showBackButton': storage.read('showBackButton') ?? true,
                  'previousPage': storage.read('previousPage'),
                });
              }
            });
          } else {
            Get.snackbar(
              'error'.tr,
              'payment_error'.tr,
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            Future.delayed(Duration(seconds: 2), () {
              Get.until((route) => Get.currentRoute == '/main-menu');
            });
          }
        } catch (error) {
          Get.snackbar(
            'error'.tr,
            'no_response_data_from_stored_procedure'.tr,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          print('Error: $error');
          Future.delayed(Duration(seconds: 2), () {
            Get.until((route) => Get.currentRoute == '/main-menu');
          });
        } finally {
          _isLoading.value = false;
        }
      } else {
        Get.snackbar(
          'error'.tr,
          'failed_to_get_checkbill'.tr,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        Future.delayed(Duration(seconds: 2), () {
          Get.until((route) => Get.currentRoute == '/main-menu');
        });
      }
    }
  }

  Future<void> printReceipt(
      double totalAmount,
      double subTotalAmount,
      dynamic tableId,
      List<Map<String, dynamic>> tableData,
      dynamic trnId,
      String paymentMethod,
      double? receivedAmount,
      double? changeAmount,
      bool isPrintBill,
      {bool isFromCartPage = false,
      double? serviceCharge,
      double? amountBFVAT,
      double? vat,
      double? rounding}) async {
    final configResponse = await _configService.getConfig(3);
    if (configResponse.isOk) {
      final configData = configResponse.body['data'] as List<dynamic>;
      final ipCheckerConfig = configData.firstWhere(
        (config) => config['CF_Name'] == 'IPReceipt',
        orElse: () => null,
      );
      final ipCheckerIp = ipCheckerConfig?['CF_Value'];
      final userData = GetStorage().read('userData');
      final sendBy = userData['UserName'] as String;
      final tableName = storage.read('tableName')?.toString() ?? '';
      final printerIp = ipCheckerIp;

      const PaperSize paper = PaperSize.mm80;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);

      try {
        final items = tableData.map((item) {
          final nameParts = (item['name'] ?? '').split('|');
          final name = nameParts[0].trim();
          final remark = nameParts.length > 1 ? nameParts[1].trim() : '';
          return {
            'name': name,
            'quantity': item['quantity'] ?? 0,
            'price': item['price'] ?? 0,
            'remark': remark,
          };
        }).toList();

        Map<String, dynamic>? orderHeaderData;
        orderHeaderData = _cachedOrderHeaderData;
        final restInfoResponse = await _restService.getRestInfo();
        final restResponse = await _restService.getRest(1);

        if (isFromCartPage) {
          orderHeaderData = {
            'Discount': 0,
            'ServiceCharge': serviceCharge ?? 0,
            'AmountBFVAT': amountBFVAT ?? 0,
            'VAT': vat ?? 0,
            'TotalSales': totalAmount,
            'OrderAmount': subTotalAmount
          };
        } else {
          if (_cachedOrderHeaderData != null) {
            orderHeaderData = _cachedOrderHeaderData;
          } else {
            final userId = GetStorage().read('userData')['UserID'];
            final orderHeaderResponse =
                await _orderService.getOrderHeader(tableId, 1, userId, -1);
            if (orderHeaderResponse.isOk &&
                orderHeaderResponse.body['data'] is List &&
                orderHeaderResponse.body['data'].isNotEmpty) {
              orderHeaderData = orderHeaderResponse.body['data'][0];

              print("Fetched new order header data");
            } else {
              print(
                  'Error: Order header data is empty or in unexpected format');
              print('Response body: ${orderHeaderResponse.body}');
              return;
            }
          }
        }

        if (restInfoResponse.isOk &&
            restResponse.isOk &&
            orderHeaderData != null) {
          final restInfo = restInfoResponse.body['data'];
          final restData = restResponse.body['data'];
          final logoUrl = restInfo['RestImgUrl_Logo'];
          final restNameTH = restData['RestNameTH'];
          final restAddr1TH = restData['RestAddr1TH'];
          final restAddr2TH = restData['RestAddr2TH'];
          final restTel = restData['RestTel'];
          final restTaxID = restData['RestTaxID'];
          final restLine2 = restData['RestLine2'];
          final facebook = restData['Facebook'];
          final instagram = restData['Instagram'];
          final line = restData['Line'];
          final discount = (orderHeaderData['Discount'] as num).toDouble();
          final serviceCharge =
              (orderHeaderData['ServiceCharge'] as num).toDouble();
          final amountBFVAT =
              (orderHeaderData['AmountBFVAT'] as num).toDouble();
          final vat = (orderHeaderData['VAT'] as num).toDouble();
          final totalSales = (orderHeaderData['TotalSales'] as num).toDouble();
          final orderAmount =
              (orderHeaderData['OrderAmount'] as num).toDouble();

          final roundedTotal = (totalSales / 1).ceil().toDouble();
          final rounding = roundedTotal - totalSales;
          final total = totalSales + rounding;
          final amt = serviceCharge + orderAmount;

          final receiptImage = await ReceiptImageGenerator.createReceiptImage(
              items,
              total,
              orderAmount,
              tableName,
              sendBy,
              DateTime.now(),
              restNameTH,
              restAddr1TH,
              restAddr2TH,
              restTel,
              restTaxID,
              restLine2,
              facebook,
              instagram,
              line,
              trnId.toString(),
              discount.toDouble(),
              serviceCharge.toDouble(),
              amountBFVAT.toDouble(),
              vat.toDouble(),
              amt.toDouble(),
              rounding.toDouble(),
              paymentMethod,
              receivedAmount,
              changeAmount,
              isPrintBill);

          final ByteData? byteData =
              await receiptImage.toByteData(format: ui.ImageByteFormat.png);
          if (byteData == null) {
            print('failed_to_convert_receipt_image_to_bytes'.tr);
            return;
          }
          final Uint8List imageBytes = byteData.buffer.asUint8List();
          final PosPrintResult res =
              await printer.connect(printerIp, port: 9100);

          if (res == PosPrintResult.success) {
            try {
              await _printLogo(printer, logoUrl, paper);
              await _printReceiptContent(printer, imageBytes);
              await _finalizePrinting(printer);

              print('receipt_printed_successfully'.tr);
              Get.snackbar(
                'success'.tr,
                'receipt_printed_successfully'.tr,
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            } catch (e) {
              print('error_during_printing'.tr + ': $e');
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
            print('failed_to_connect_to_printer'.tr + ': ${res.msg}');
            Get.snackbar(
              'error'.tr,
              '${('failed_to_connect_to_printer').tr}: ${('printer_no').tr} ${ipCheckerConfig?['CF_Name'] ?? 'unknown'}',
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
          }
        } else {
          print('failed_to_get_restaurant_information'.tr);
          Get.snackbar(
            'error'.tr,
            'failed_to_get_restaurant_information'.tr,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        print('error_printing_receipt'.tr + ': $e');
        Get.snackbar(
          'error'.tr,
          'error_printing_receipt'.tr + ': $e',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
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
          await _printWithRetry(printer, () => printer.feed(1));
        }
      }
    } catch (e) {
      print('Error printing logo: $e');
    }
  }

  Future<void> _printReceiptContent(
      NetworkPrinter printer, Uint8List imageBytes) async {
    final img.Image? image = img.decodeImage(imageBytes);
    if (image != null) {
      int chunkHeight = 2500;
      for (int i = 0; i < image.height; i += chunkHeight) {
        int height = min(chunkHeight, image.height - i);
        img.Image chunk = img.copyCrop(image, 0, i, image.width, height);
        bool success =
            await _printWithRetry(printer, () => printer.image(chunk));
        if (!success) {
          print('Failed to print chunk. Retrying...');
          i -= chunkHeight;
          continue;
        }
        await Future.delayed(Duration(milliseconds: 500));
        if (i + chunkHeight < image.height) {
          await _printWithRetry(printer, () => printer.feed(1));
        }
      }
    }
  }

  Future<void> _finalizePrinting(NetworkPrinter printer) async {
    await _printWithRetry(printer, () => printer.feed(4));

    bool cutSuccess = await _printWithRetry(printer, () async {
      print('cut_command_sent_successfully'.tr);
      printer.cut();
    }, maxRetries: 5);

    if (!cutSuccess) {
      print('failed_to_cut_paper_please_cut_manually'.tr);
      Get.snackbar(
        'warning'.tr,
        'failed_to_cut_paper_please_cut_manually'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }
}
