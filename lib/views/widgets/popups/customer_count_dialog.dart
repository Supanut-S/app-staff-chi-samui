import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CustomerCountDialog extends StatefulWidget {
  final Function(int, String) onSubmit;
  final String tableName;
  final String dialogType;

  const CustomerCountDialog({
    Key? key,
    required this.onSubmit,
    required this.tableName,
    required this.dialogType,
  }) : super(key: key);

  @override
  State<CustomerCountDialog> createState() => _CustomerCountDialogState();
}

class _CustomerCountDialogState extends State<CustomerCountDialog> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  String? _errorText;
  final FocusNode _focusNode = FocusNode();
  bool _isDropdownOpen = false;

  @override
  void dispose() {
    _controller.dispose();
    _remarkController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleNumberInput(String number) {
    setState(() {
      _controller.text = number;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      _errorText = null;
      _isDropdownOpen = false;
    });
  }

  void _handleSubmit() {
    if (widget.dialogType == '#CUST' && _controller.text.isEmpty) {
      setState(() {
        _errorText = 'please_enter_customer_count'.tr;
      });
      return;
    }

    final count =
        widget.dialogType == '#ORDER' ? 1 : int.tryParse(_controller.text) ?? 0;

    if (widget.dialogType == '#CUST' && (count <= 0 || count > 99)) {
      setState(() {
        _errorText = 'please_enter_valid_number'.tr;
      });
      return;
    }

    widget.onSubmit(count, _remarkController.text);
    Get.back();
  }

  Widget _buildNumberDropdown() {
    final selectedNumber = int.tryParse(_controller.text) ?? 0;

    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 200,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(20, (index) {
              final number = index + 1;
              final isSelected = number == selectedNumber;
              return StatefulBuilder(
                builder: (context, setState) {
                  return MouseRegion(
                    onEnter: (_) => setState(() => _hoveredIndex = index),
                    onExit: (_) => setState(() => _hoveredIndex = -1),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : _hoveredIndex == index
                                ? Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.1)
                                : null,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: ListTile(
                        dense: true,
                        title: Text(
                          number.toString(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : _hoveredIndex == index
                                    ? Theme.of(context).primaryColor
                                    : null,
                            fontWeight: (isSelected || _hoveredIndex == index)
                                ? FontWeight.bold
                                : null,
                          ),
                        ),
                        onTap: () => _handleNumberInput(number.toString()),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  int _hoveredIndex = -1;

  @override
  Widget build(BuildContext context) {
    String dialogTitle = '';
    if (widget.dialogType == '#ORDER') {
      dialogTitle =
          '${'enter_order_number_or_remark'.tr}\n${'table'.tr} ${widget.tableName}';
    } else {
      dialogTitle =
          '${'enter_customer_count'.tr}\n${'table'.tr} ${widget.tableName}';
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dialogTitle,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  if (widget.dialogType == '#CUST') ...[
                    TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      decoration: InputDecoration(
                        labelText: 'customer_count'.tr,
                        errorText: _errorText,
                        border: OutlineInputBorder(),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_controller.text.isNotEmpty)
                              IconButton(
                                icon: Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _controller.clear();
                                    _errorText = null;
                                  });
                                },
                              ),
                            IconButton(
                              icon: Icon(
                                _isDropdownOpen
                                    ? Icons.arrow_drop_up
                                    : Icons.arrow_drop_down,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isDropdownOpen = !_isDropdownOpen;
                                  if (_isDropdownOpen) {
                                    _focusNode.unfocus();
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _isDropdownOpen = false;
                        });
                      },
                      onChanged: (value) {
                        setState(() {
                          _errorText = null;
                        });
                      },
                    ),
                    SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _remarkController,
                    decoration: InputDecoration(
                      labelText: widget.dialogType == '#ORDER'
                          ? 'order_number_or_remark'.tr
                          : 'remark'.tr,
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text('cancel'.tr),
                      ),
                      SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _handleSubmit,
                        child: Text('confirm'.tr),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isDropdownOpen && widget.dialogType == '#CUST')
            Positioned(
              top: 130,
              left: 16,
              right: 16,
              child: _buildNumberDropdown(),
            ),
        ],
      ),
    );
  }
}
