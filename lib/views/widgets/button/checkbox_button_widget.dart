import 'package:flutter/material.dart';
import 'package:ThanvasuCafe_StaffOrder/models/menu_detail_models.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CustomCheckboxListTile extends StatefulWidget {
  final List<MenuOption> options;
  final Function(int) onOptionSelected;
  final int initialIndex;
  Function(List<MenuOption>)? selectedOptions;
  final List<int> initialIndices;
  final List<Map<String, Object>> initialSelectedOptionIds;

  CustomCheckboxListTile(
      {Key? key,
      required this.options,
      required this.onOptionSelected,
      this.initialIndex = 0,
      this.selectedOptions,
      this.initialSelectedOptionIds = const [],
      this.initialIndices = const []})
      : super(key: key);

  @override
  _CustomCheckboxListTileState createState() => _CustomCheckboxListTileState();
}

class _CustomCheckboxListTileState extends State<CustomCheckboxListTile> {
  late int selectedOptionIndex;
  final NumberFormat priceFormat = NumberFormat('#,##0.00', 'th_TH');

  Map<int, List<int>> selectedOptionIndices = {};
  List<MenuOption> getSelectedOptions() {
    List<MenuOption> selectedOptions = [];
    for (int catRemarkId in selectedOptionIndices.keys) {
      List<int> selectedIndices = selectedOptionIndices[catRemarkId]!;
      for (int index in selectedIndices) {
        MenuOption option = widget.options.firstWhere((opt) =>
            opt.catRemarkId == catRemarkId &&
            opt.id == widget.options[index].id);
        selectedOptions.add(option);
      }
    }
    return selectedOptions;
  }

  bool canSelectMoreOptions(MenuOption option) {
    int selectedCount = selectedOptionIndices[option.catRemarkId]?.length ?? 0;
    if (option.catRemarkRequired == 'Y') {
      switch (option.catRemarkOption) {
        case '>=':
          return true;
        case '<=':
          return selectedCount < option.catRemarkNumber;
        case '=':
          return selectedCount < option.catRemarkNumber;
        default:
          return true;
      }
    } else {
      switch (option.catRemarkOption) {
        case '>=':
          return selectedCount + 1 >= option.catRemarkNumber;
        case '<=':
          return selectedCount + 1 <= option.catRemarkNumber;
        case '=':
          return selectedCount + 1 <= option.catRemarkNumber;
        case 'N':
          return true;
        default:
          return true;
      }
    }
  }

  void _handleOptionSelection(MenuOption option) {
    setState(() {
      int optionIndex = widget.options.indexWhere(
        (opt) => opt.id == option.id && opt.catRemarkId == option.catRemarkId,
      );
      bool isCurrentlySelected =
          selectedOptionIndices[option.catRemarkId]?.contains(optionIndex) ??
              false;
      if (option.catRemarkRequired == 'Y' &&
          option.catRemarkOption == '=' &&
          option.catRemarkNumber == 1) {
        if (isCurrentlySelected) {
          selectedOptionIndices[option.catRemarkId]?.clear();

          widget.onOptionSelected(-1);
        } else {
          selectedOptionIndices[option.catRemarkId]?.clear();
          selectedOptionIndices[option.catRemarkId] = [optionIndex];

          widget.onOptionSelected(option.id);
        }
      } else {
        if (isCurrentlySelected) {
          selectedOptionIndices[option.catRemarkId]?.remove(optionIndex);

          widget.onOptionSelected(-1);
        } else if (canSelectMoreOptions(option)) {
          selectedOptionIndices[option.catRemarkId]?.add(optionIndex);

          widget.onOptionSelected(option.id);
        }
      }
      widget.selectedOptions?.call(getSelectedOptions());
    });
  }

  @override
  void initState() {
    super.initState();
    for (var option in widget.options) {
      selectedOptionIndices[option.catRemarkId] = [];
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var selectedOption in widget.initialSelectedOptionIds) {
        final catRemarkId = selectedOption['catRemarkId'];
        final optionId = selectedOption['id'];

        final int optionIndex = widget.options.indexWhere(
          (opt) => opt.catRemarkId == catRemarkId && opt.id == optionId,
        );

        if (optionIndex != -1) {
          MenuOption option = widget.options[optionIndex];
          if (canSelectMoreOptions(option)) {
            selectedOptionIndices[option.catRemarkId]?.add(optionIndex);
            widget.onOptionSelected(option.id);
          }
        }
      }

      if (widget.selectedOptions != null) {
        widget.selectedOptions!(getSelectedOptions());
      }

      setState(() {});
    });
  }

  Widget build(BuildContext context) {
    Map<String, List<MenuOption>> optionGroups = {};
    for (var option in widget.options) {
      optionGroups.putIfAbsent(option.catRemarkName, () => []).add(option);
    }

    return Column(
      children: optionGroups.entries.map((entry) {
        String catRemarkName = entry.key;
        List<MenuOption> groupOptions = entry.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (catRemarkName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Text(
                      catRemarkName,
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(width: 5),
                    if (groupOptions.isNotEmpty)
                      Text(
                        groupOptions.first.catRemarkOption == '>='
                            ? '(${'select_more'.tr} ${groupOptions.first.catRemarkNumber} ${'menu_order_more'.tr})'
                            : groupOptions.first.catRemarkOption == '<='
                                ? '(${'select_less'.tr} ${groupOptions.first.catRemarkNumber} ${'menu_order'.tr})'
                                : groupOptions.first.catRemarkOption == '='
                                    ? '(${'select_equal'.tr} ${groupOptions.first.catRemarkNumber} ${'menu_order'.tr})'
                                    : '(${'select_no_required'.tr})',
                        style: TextStyle(fontSize: 14),
                      ),
                    if (groupOptions.first.catRemarkRequired.isNotEmpty)
                      Text(
                        groupOptions.first.catRemarkRequired == 'Y'
                            ? ' *${'required'.tr}'
                            : '*${'not_required'.tr}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                        ),
                      ),
                  ],
                ),
              ),
            ...groupOptions.map((option) {
              bool isSelected =
                  selectedOptionIndices[option.catRemarkId]?.contains(
                        widget.options.indexWhere(
                          (opt) =>
                              opt.id == option.id &&
                              opt.catRemarkId == option.catRemarkId,
                        ),
                      ) ??
                      false;
              return InkWell(
                onTap: option.catRemarkOption == 'N'
                    ? null
                    : () {
                        _handleOptionSelection(option);
                      },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Checkbox(
                      activeColor: ThanvasuCafe_StaffOrderColors.darkRed,
                      value: isSelected,
                      onChanged: option.catRemarkOption == 'N'
                          ? null
                          : (bool? value) {
                              _handleOptionSelection(option);
                            },
                      fillColor: option.catRemarkOption == 'N'
                          ? MaterialStateProperty.all<Color>(Colors.grey)
                          : null,
                      checkColor:
                          option.catRemarkOption == 'N' ? Colors.white : null,
                    ),
                    Expanded(
                      child: Text(
                        option.description,
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    Text(
                      '฿${priceFormat.format(option.price)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        );
      }).toList(),
    );
  }
}
