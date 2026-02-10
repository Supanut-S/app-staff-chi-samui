import 'package:ThanvasuCafe_StaffOrder/services/menu_order.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/models/menu_detail_models.dart';
import 'package:ThanvasuCafe_StaffOrder/models/menu_order_models.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/appbar/appbar_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/button/checkbox_button_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/button/custom_elevated_button_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/button/quantity_button_widget.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';

class OrderDetailPage extends StatefulWidget {
  final MenuItem item;
  final MenuOption? selectedOption;
  final int initialQuantity;
  final int initialSelected;
  final String initialRemarks;
  final bool showOptions;
  final String imageUrl;
  final List<Map<String, Object>> initialSelectedOptionIds;

  OrderDetailPage({
    Key? key,
    required this.item,
    this.selectedOption,
    this.initialQuantity = 1,
    this.initialRemarks = '',
    this.initialSelected = 0,
    this.showOptions = true,
    required this.imageUrl,
    this.initialSelectedOptionIds = const [],
  }) : super(key: key);

  @override
  _OrderDetailPageState createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  TextEditingController remarksController = TextEditingController();
  bool isLoading = true;
  int quantity = 1;
  double totalPrice = 0.0;
  double totalSelect = 0.0;
  bool isSpecial = false;
  int selectedOptionIndex = 0;
  MenuOption? selectedOption;
  List<MenuOption> options = [];
  List<Map<String, Object>> selectedOptions = [];
  bool canAddToCart = false;

  Future<void> fetchOrderRemarkData() async {
    final productId = widget.item.id;

    final response =
        await Get.find<MenuOrderService>().getOrderRemark(productId);
    if (response.statusCode == 200) {
      final responseData = response.body;
      if (responseData['data'] != null && responseData['data'].isNotEmpty) {
        final remarkData = responseData['data'][0]['Remark'];

        if (remarkData != null && remarkData.isNotEmpty) {
          setState(() {
            options = remarkData.expand<MenuOption>((remark) {
              final catRemarkName = remark['CatRemarkName'];
              final catRemarkId = remark['CatRemarkID'];
              final catRemarkNumber = remark['CatRemarkNumber'];
              final catRemarkOption = remark['CatRemarkOption'];
              final catRemarkRequired = remark['CatRemarkRequired'];
              final productItems = remark['ProductItem'] as List<dynamic>;
              return productItems.map<MenuOption>((item) {
                return MenuOption(
                  catRemarkName: catRemarkName.toString(),
                  catRemarkId: catRemarkId,
                  catRemarkNumber: catRemarkNumber,
                  catRemarkOption: catRemarkOption,
                  catRemarkRequired: catRemarkRequired,
                  id: item['ProductRemarkID'],
                  description: item['ProductRemarkName'],
                  price: item['ProductRemarkPrice'],
                );
              });
            }).toList();
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchOrderRemarkData();

    quantity = widget.initialQuantity;
    calculateTotalPrice();
    remarksController.text = widget.initialRemarks;
  }

  void calculateTotalPrice([double? initialTotalOptionPrice]) {
    double basePrice = double.parse(widget.item.price);
    double totalOptionPrice = 0;

    for (Map<String, Object> selectedOption in selectedOptions) {
      MenuOption option = selectedOption['option'] as MenuOption;
      totalOptionPrice += option.price.toDouble();
    }

    totalSelect = basePrice + totalOptionPrice;
    totalPrice = (basePrice + totalOptionPrice) * quantity;
  }

  void onAddToCartPressed() {
    MenuOption? selectedOption;

    if (widget.showOptions) {
      if (selectedOptionIndex != null &&
          selectedOptionIndex >= 0 &&
          selectedOptionIndex < options.length) {
        selectedOption = options[selectedOptionIndex];
      } else if (options.isNotEmpty) {
        selectedOption = options.first;
      } else {
        selectedOption = null;
      }
    } else {
      selectedOption = null;
    }

    Get.back(result: {
      'quantity': quantity,
      'selectedOption': selectedOption,
      'selectedOptions': this.selectedOptions,
      'totalPrice': totalSelect,
      'remarks': remarksController?.text ?? '',
    });
  }

  void onAddToCartDisabled() {
    // ไม่ทำอะไร เนื่องจากปุ่มไม่สามารถกดได้
  }

  @override
  Widget build(BuildContext context) {
    Map<String, List<MenuOption>> optionGroups = {};
    for (var option in options) {
      optionGroups.putIfAbsent(option.catRemarkName, () => []).add(option);
    }
    bool allRequiredOptionsSelected = true;
    for (var entry in optionGroups.entries) {
      List<MenuOption> groupOptions = entry.value;
      if (groupOptions.first.catRemarkRequired == 'Y') {
        if (selectedOptions
            .where((selectedOption) =>
                selectedOption['catRemarkName'] ==
                groupOptions.first.catRemarkName)
            .isEmpty) {
          allRequiredOptionsSelected = false;
        }
      }
    }
    canAddToCart = allRequiredOptionsSelected;
    return Scaffold(
        appBar: CustomAppBar(),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: double.infinity,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  widget.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (BuildContext context,
                                      Object exception,
                                      StackTrace? stackTrace) {
                                    return Image.asset(
                                      'assets/images/thanvasu_logo.png',
                                      fit: BoxFit.cover,
                                    );
                                  },
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10, bottom: 10),
                              child: Text(
                                widget.item.name,
                                style: TextStyle(
                                    fontSize: 24.0,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black),
                              ),
                            ),
                            if (widget.showOptions)
                              Container(
                                decoration: BoxDecoration(
                                    color:
                                        ThanvasuCafe_StaffOrderColors.darkRed,
                                    border: Border.all(
                                        color: ThanvasuCafe_StaffOrderColors
                                            .darkRed,
                                        width: 0.2),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text(
                                    'select'.tr,
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            if (widget.showOptions)
                              CustomCheckboxListTile(
                                options: options,
                                onOptionSelected: (int id) {
                                  setState(() {
                                    selectedOptionIndex = options.indexWhere(
                                        (option) => option.id == id);
                                    calculateTotalPrice();
                                  });
                                },
                                initialSelectedOptionIds:
                                    widget.initialSelectedOptionIds,
                                selectedOptions:
                                    (List<MenuOption> selectedOptions) {
                                  setState(() {
                                    this.selectedOptions =
                                        selectedOptions.map((option) {
                                      return {
                                        'catRemarkName': option.catRemarkName,
                                        'option': option,
                                      };
                                    }).toList();
                                    calculateTotalPrice();
                                    print('Selected $selectedOptions');
                                  });
                                },
                              ),
                            TextField(
                              controller: remarksController,
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 8.0, horizontal: 10.0),
                                hintText: 'note'.tr,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.grey, width: 0.5),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.grey, width: 0.5),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(width: 0.5),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20.0),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      right: 15, left: 15),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      QuantityButton(
                                        icon: Icons.remove,
                                        iconSize: 30.0,
                                        onPressed: () {
                                          setState(() {
                                            if (quantity > 1) {
                                              quantity--;
                                              calculateTotalPrice();
                                            }
                                          });
                                        },
                                        iconColor: Colors.black,
                                      ),
                                      SizedBox(width: 10),
                                      Text('$quantity',
                                          style: TextStyle(fontSize: 30)),
                                      SizedBox(width: 10),
                                      QuantityButton(
                                        icon: Icons.add,
                                        iconSize: 30.0,
                                        onPressed: () {
                                          setState(() {
                                            quantity++;
                                            calculateTotalPrice();
                                          });
                                        },
                                        iconColor: Colors.black,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Text("฿${totalPrice.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black)),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: CustomElevatedButton(
                              text: 'add_to_card'.tr,
                              onPressed: canAddToCart
                                  ? onAddToCartPressed
                                  : onAddToCartDisabled,
                              backgroundColor: canAddToCart
                                  ? ThanvasuCafe_StaffOrderColors.darkRed
                                  : Colors.grey,
                              textColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ));
  }
}
