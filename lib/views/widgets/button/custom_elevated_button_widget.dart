import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';

class CustomElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color textColor;
  final double fontSize;
  final BorderRadiusGeometry borderRadius;

  const CustomElevatedButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.textColor = Colors.black,
    this.fontSize = 18.0,
    this.borderRadius = const BorderRadius.only(
      topLeft: Radius.circular(10.0),
      topRight: Radius.circular(10.0),
      bottomLeft: Radius.circular(10.0),
      bottomRight: Radius.circular(10.0),
    ),
  }) : super(key: key);

  Color _determineBackgroundColor() {
    String textLower = text.toLowerCase();
    if (textLower == 'waittng_order'.tr) {
      return Colors.blue;
    } else if (textLower == 'prepare_order'.tr) {
      return Colors.yellow.shade700;
    } else if (textLower == 'succeed_order'.tr) {
      return ThanvasuCafe_StaffOrderColors.green.shade50;
    } else if (textLower == 'cancel_order'.tr) {
      return Colors.red.shade700;
    } else {
      return backgroundColor ?? ThanvasuCafe_StaffOrderColors.orange.shade100;
    }
  }

  Color _determineTextColor() {
    String textLower = text.toLowerCase();
    if (textLower == 'waittng_order'.tr) {
      return Colors.white;
    } else if (textLower == 'prepare_order'.tr) {
      return Colors.white;
    } else if (textLower == 'succeed_order'.tr) {
      return Colors.white;
    } else if (textLower == 'cancel_order'.tr) {
      return Colors.white;
    } else {
      return textColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    Color effectiveBackgroundColor = _determineBackgroundColor();
    Color effectiveTextColor = _determineTextColor();

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: effectiveBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: fontSize, color: effectiveTextColor),
      ),
    );
  }
}
