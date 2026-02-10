import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';

class SearchTextField extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final VoidCallback? onClear;
  final bool showClearIconInitially;

  const SearchTextField({
    Key? key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.showClearIconInitially = true, // ค่าเริ่มต้นเป็น true
  }) : super(key: key);

  @override
  _SearchTextFieldState createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends State<SearchTextField> {
  late bool _showClearIcon;

  @override
  void initState() {
    super.initState();
    _showClearIcon = widget.showClearIconInitially;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _showClearIcon =
          widget.controller.text.isNotEmpty || widget.showClearIconInitially;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: 40.0,
        ),
        child: TextField(
          controller: widget.controller,
          onChanged: (value) {
            widget.onChanged(value);
            setState(() {
              _showClearIcon =
                  value.isNotEmpty || widget.showClearIconInitially;
            });
          },
          decoration: InputDecoration(
            hintText: 'search'.tr,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(
                color: ThanvasuCafe_StaffOrderColors.darkblue.shade50,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(
                color: ThanvasuCafe_StaffOrderColors.darkblue.shade50,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide(
                color: ThanvasuCafe_StaffOrderColors.darkblue.shade50,
              ),
            ),
            prefixIcon: Icon(
              Icons.search,
              color: ThanvasuCafe_StaffOrderColors.darkblue.shade50,
              size: 20.0,
            ),
            suffixIcon: _showClearIcon
                ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: ThanvasuCafe_StaffOrderColors.darkblue.shade50,
                      size: 20.0,
                    ),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onChanged('');
                      widget.onClear?.call();
                      setState(() {
                        _showClearIcon = widget.showClearIconInitially;
                      });
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
