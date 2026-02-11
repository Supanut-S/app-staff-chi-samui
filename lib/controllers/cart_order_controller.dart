import 'package:app_staff_order_khaothong_hill/controllers/config_controller.dart';
import 'package:app_staff_order_khaothong_hill/controllers/counter_controller.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_detail_models.dart';
import 'package:app_staff_order_khaothong_hill/services/config_service.dart';
import 'package:app_staff_order_khaothong_hill/utils/receipt_image_generator_order.dart';
import 'package:collection/collection.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/models/menu_order_models.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;

class CartController extends GetxController {
  final ConfigService _configService = Get.put(ConfigService());
  final storage = GetStorage();
  var cartItems = <MenuItem>[].obs;
  var cartQuantities = <int>[].obs;
  var cartOptions = <List<MenuOption>?>[].obs;
  var cartPrices = <double>[].obs;
  var cartRemarks = <String>[].obs;
  final isLoading = false.obs;

  var memberInfo = ''.obs;

  void updateMemberInfo(String info) {
    memberInfo.value = info;
  }

  void addToCart(MenuItem item, int quantity,
      {List<MenuOption>? selectedOption, double? totalPrice, String? remarks}) {
    int index = cartItems.indexWhere((cartItem) =>
        cartItem.id == item.id &&
        const DeepCollectionEquality()
            .equals(cartOptions[cartItems.indexOf(cartItem)], selectedOption));

    if (index != -1) {
      cartQuantities[index] = quantity;
      cartPrices[index] = totalPrice ?? double.parse(item.price);
      cartRemarks[index] = remarks ?? '';
    } else {
      cartItems.add(item);
      cartQuantities.add(quantity);
      cartOptions.add(selectedOption);
      cartPrices.add(totalPrice ?? double.parse(item.price));
      cartRemarks.add(remarks ?? '');
    }
    update();
    printCurrentCartState();
  }

  int getTotalQuantityForItem(MenuItem item) {
    int totalQuantity = 0;
    for (int i = 0; i < cartItems.length; i++) {
      if (cartItems[i].name == item.name) {
        totalQuantity += cartQuantities[i];
      }
    }
    return totalQuantity;
  }

  double get subtotal {
    double _subtotal = 0.0;
    for (int i = 0; i < cartItems.length; i++) {
      _subtotal += cartPrices[i] * cartQuantities[i];
    }
    return _subtotal;
  }

  double get serviceCharge {
    final configData =
        Get.find<ConfigController>().config['data'] as List<dynamic>?;
    final showServiceCharge = configData?.firstWhere(
            (config) => config['CF_Name'] == "ST_FlagUI_Service",
            orElse: () => {'CF_Value': 'N'})['CF_Value'] ==
        'Y';
    return showServiceCharge ? subtotal * 0.05 : 0;
  }

  double get amountBeforeVat => subtotal + serviceCharge;

  double get vat {
    final configData =
        Get.find<ConfigController>().config['data'] as List<dynamic>?;
    final showVat = configData?.firstWhere(
            (config) => config['CF_Name'] == "ST_FlagUI_Vat",
            orElse: () => {'CF_Value': 'N'})['CF_Value'] ==
        'Y';
    return showVat ? amountBeforeVat * 0.07 : 0;
  }

  double get rounding {
    double amountBeforeRounding = amountBeforeVat + vat;
    double roundedTotal = (amountBeforeRounding / 1).ceil() * 1.0;
    return roundedTotal - amountBeforeRounding;
  }

  double get total => amountBeforeVat + vat + rounding;

  double getMenuItemPrice(MenuItem item, MenuOption? option) {
    final index = cartItems.indexOf(item);
    final optionIndex = cartOptions.indexOf(option);

    if (index != -1 && optionIndex != -1 && index == optionIndex) {
      return cartPrices[index];
    }
    return double.parse(item.price);
  }

  void removeFromCartGeneral(MenuItem item) {
    final index = cartItems.indexWhere((cartItem) => cartItem.id == item.id);

    if (index != -1) {
      cartItems.removeAt(index);
      cartQuantities.removeAt(index);
      cartOptions.removeAt(index);
      cartPrices.removeAt(index);
      cartRemarks.removeAt(index);
      clearQuantityAfterRemove(item);
      update();
    }
  }

  void printCurrentCartState() {
    for (int i = 0; i < cartItems.length; i++) {}
  }

  void clearQuantityAfterRemove(MenuItem item) {
    final String category = item.type;
    final CounterController counterController =
        Get.find<CounterController>(tag: category);
    final int index =
        cartItems.indexWhere((cartItem) => cartItem.id == item.id);

    if (index != -1) {
      counterController.reset(index);
    }
  }

  List<Map<String, dynamic>> getUniqueItemsWithOptions() {
    List<Map<String, dynamic>> uniqueItems = [];

    for (int i = 0; i < cartItems.length; i++) {
      bool isUnique = true;
      for (int j = 0; j < uniqueItems.length; j++) {
        if (cartItems[i].name == uniqueItems[j]['item'].name &&
            cartOptions[i] == uniqueItems[j]['selectedOption']) {
          isUnique = false;
          break;
        }
      }
      if (isUnique) {
        uniqueItems.add({
          'item': cartItems[i],
          'selectedOption': cartOptions[i],
        });
      }
    }

    return uniqueItems;
  }

  String getRemarksForItemAndOption(
      MenuItem item, List<MenuOption>? selectedOptions) {
    String remarks = '';
    for (int i = 0; i < cartItems.length; i++) {
      if (cartItems[i].name == item.name &&
          const DeepCollectionEquality()
              .equals(cartOptions[i], selectedOptions)) {
        remarks = cartRemarks[i];
        break;
      }
    }
    return remarks;
  }

  int getQuantityForItemAndOption(
      MenuItem item, List<MenuOption>? selectedOptions) {
    int quantity = 0;
    for (int i = 0; i < cartItems.length; i++) {
      if (cartItems[i].name == item.name &&
          const DeepCollectionEquality()
              .equals(cartOptions[i], selectedOptions)) {
        quantity += cartQuantities[i];
      }
    }
    return quantity;
  }

  double getPriceForItemAndOption(
      MenuItem item, List<MenuOption>? selectedOptions) {
    double price = 0;
    for (int i = 0; i < cartItems.length; i++) {
      if (cartItems[i].name == item.name &&
          const DeepCollectionEquality()
              .equals(cartOptions[i], selectedOptions)) {
        price += cartPrices[i];
      }
    }
    return price;
  }

  void removeFromCart(MenuItem item, List<MenuOption>? selectedOptions) {
    List<int> indexes = [];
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
      }).join(' | ');
    }

    for (int i = 0; i < cartItems.length; i++) {
      if (cartItems[i].name == item.name &&
          getSelectedOptionsDescription(cartOptions[i]) ==
              getSelectedOptionsDescription(selectedOptions)) {
        indexes.add(i);
      }
    }
    for (int i = indexes.length - 1; i >= 0; i--) {
      cartItems.removeAt(indexes[i]);
      cartQuantities.removeAt(indexes[i]);
      cartOptions.removeAt(indexes[i]);
      cartPrices.removeAt(indexes[i]);
      cartRemarks.removeAt(indexes[i]);
    }
    update();
  }

  void clearCart() {
    cartItems.clear();
    cartQuantities.clear();
    cartOptions.clear();
    cartPrices.clear();
    cartRemarks.clear();
    update();
  }

  Future<void> printReceiptOverNetwork(
    List<Map<String, dynamic>> items,
    double total,
    String tableId,
    String tableName,
    DateTime orderTime,
    String printerIp,
  ) async {
    final userData = GetStorage().read('userData');
    final sendBy = userData['UserName'];
    const PaperSize paper = PaperSize.mm80;

    final profile = await CapabilityProfile.load();
    final printer = NetworkPrinter(paper, profile);

    try {
      final PosPrintResult res = await printer.connect(printerIp, port: 9100);
      print('Printer connection result: ${res.msg}');

      if (res == PosPrintResult.success) {
        final receiptImage = await KitchenOrderImageGenerator.createOrderImage(
            items, tableName, orderTime, sendBy);
        final receiptBytes =
            await receiptImage.toByteData(format: ui.ImageByteFormat.png);

        if (receiptBytes != null) {
          final img.Image? image =
              img.decodeImage(receiptBytes.buffer.asUint8List());
          if (image != null) {
            printer.image(image);
          }
        }

        printer.feed(2);
        printer.cut();
        printer.disconnect();
      }

      print('Print result: ${res.msg}');
    } catch (e) {
      print('Error printing: $e');
    }
  }

  Future<void> printNewOrderItems(List<Map<String, dynamic>> orderItems,
      String tableId, String tableName) async {
    final itemsToPrint =
        orderItems.where((item) => item['FlagSend'] == 1).toList();

    if (itemsToPrint.isNotEmpty) {
      final configResponse = await _configService.getConfig(3);
      if (configResponse.isOk) {
        final configData = configResponse.body['data'] as List<dynamic>;

        final allItems = itemsToPrint
            .where((item) => item['ProductCatName'] == 'ALL')
            .toList();
        final oneItems = itemsToPrint
            .where((item) => item['ProductCatName'] == 'ONE')
            .toList();
        final itemItems = itemsToPrint
            .where((item) => item['ProductCatName'] == 'ITEM')
            .toList();

        final ipCheckerConfig = configData.firstWhere(
          (config) => config['CF_Name'] == 'IPChecker2',
          orElse: () => null,
        );
        final ipCheckerIp = ipCheckerConfig?['CF_Value'];

        if (ipCheckerIp != null) {
          await printAllItemsOnChecker(
              itemsToPrint, tableId, tableName, ipCheckerIp);
        }

        if (allItems.isNotEmpty) {
          await printAllItems(allItems, tableId, tableName, configData);
        }

        for (var item in oneItems) {
          await printOneItem(item, tableId, tableName, configData);
        }

        for (var item in itemItems) {
          await printItemItem(item, tableId, tableName, configData);
        }
      } else {
        print('Failed to fetch printer config');
      }
    }
  }

  Future<void> printReceiptForItem(Map<String, dynamic> item, String tableId,
      String tableName, String printerIp) async {
    final productNameParts = item['ProductName'].split('|');
    final productName = productNameParts[0].trim();
    final remark =
        productNameParts.length > 1 ? productNameParts[1].trim() : '';

    final itemForPrinting = {
      'name': productName,
      'quantity': item['OrderQTY'],
      'price': item['ProducrPrice'],
      'remark': remark,
    };

    final orderDate = DateTime.parse(item['CreateDate']);

    await printReceiptOverNetwork(
      [itemForPrinting],
      (item['OrderAmount'] as num).toDouble(),
      tableId,
      tableName,
      orderDate,
      printerIp,
    );
  }

  Future<void> printAllItems(List<Map<String, dynamic>> items, String tableId,
      String tableName, List<dynamic> configData) async {
    final catName = items.first['CatName'];
    final ipConfig = configData.firstWhere(
      (config) => config['CF_Name'] == 'IP$catName',
      orElse: () => null,
    );

    if (ipConfig != null) {
      final printerIp = ipConfig['CF_Value'];
      final itemsForPrinting = items.map((item) {
        final productNameParts = item['ProductName'].split('|');
        return {
          'name': productNameParts[0].trim(),
          'quantity': item['OrderQTY'],
          'price': item['ProducrPrice'],
          'remark':
              productNameParts.length > 1 ? productNameParts[1].trim() : '',
        };
      }).toList();

      final totalAmount = items.fold<double>(
          0, (sum, item) => sum + (item['OrderAmount'] as num).toDouble());

      final DateFormat format = DateFormat("dd MMM yyyy HH:mm:ss:SSS");
      final orderDate = format.parse(items.first['CreateDate']);

      await printReceiptOverNetwork(
        itemsForPrinting,
        totalAmount,
        tableId,
        tableName,
        orderDate,
        printerIp,
      );
    } else {
      print('No printer IP found for CatName: $catName');
    }
  }

  Future<void> printAllItemsOnChecker(List<Map<String, dynamic>> items,
      String tableId, String tableName, String printerIp) async {
    final itemsForPrinting = items.map((item) {
      final productNameParts = item['ProductName'].split('|');
      return {
        'name': productNameParts[0].trim(),
        'quantity': item['OrderQTY'],
        'price': item['ProducrPrice'],
        'remark': productNameParts.length > 1 ? productNameParts[1].trim() : '',
      };
    }).toList();

    final totalAmount = items.fold<double>(
        0, (sum, item) => sum + (item['OrderAmount'] as num).toDouble());

    final DateFormat format = DateFormat("dd MMM yyyy HH:mm:ss:SSS");
    final orderDate = format.parse(items.first['CreateDate']);

    await printReceiptOverNetwork(
      itemsForPrinting,
      totalAmount,
      tableId,
      tableName,
      orderDate,
      printerIp,
    );
  }

  Future<void> printOneItem(Map<String, dynamic> item, String tableId,
      String tableName, List<dynamic> configData) async {
    final catName = item['CatName'];
    final ipConfig = configData.firstWhere(
      (config) => config['CF_Name'] == 'IP$catName',
      orElse: () => null,
    );

    if (ipConfig != null) {
      final printerIp = ipConfig['CF_Value'];
      final productNameParts = item['ProductName'].split('|');
      final itemForPrinting = {
        'name': productNameParts[0].trim(),
        'quantity': 1,
        'price': item['ProducrPrice'],
        'remark': productNameParts.length > 1 ? productNameParts[1].trim() : '',
      };

      final DateFormat format = DateFormat("dd MMM yyyy HH:mm:ss:SSS");
      final orderDate = format.parse(item['CreateDate']);

      for (int i = 0; i < item['OrderQTY']; i++) {
        await printReceiptOverNetwork(
          [itemForPrinting],
          (item['ProducrPrice'] as num).toDouble(),
          tableId,
          tableName,
          orderDate,
          printerIp,
        );
      }
    } else {
      print('No printer IP found for CatName: $catName');
    }
  }

  Future<void> printItemItem(Map<String, dynamic> item, String tableId,
      String tableName, List<dynamic> configData) async {
    final catName = item['CatName'];
    final ipConfig = configData.firstWhere(
      (config) => config['CF_Name'] == 'IP$catName',
      orElse: () => null,
    );

    if (ipConfig != null) {
      final printerIp = ipConfig['CF_Value'];
      final productNameParts = item['ProductName'].split('|');
      final itemForPrinting = {
        'name': productNameParts[0].trim(),
        'quantity': item['OrderQTY'],
        'price': item['ProducrPrice'],
        'remark': productNameParts.length > 1 ? productNameParts[1].trim() : '',
      };

      final DateFormat format = DateFormat("dd MMM yyyy HH:mm:ss:SSS");
      final orderDate = format.parse(item['CreateDate']);

      await printReceiptOverNetwork(
        [itemForPrinting],
        (item['OrderAmount'] as num).toDouble(),
        tableId,
        tableName,
        orderDate,
        printerIp,
      );
    } else {
      print('No printer IP found for CatName: $catName');
    }
  }
}
