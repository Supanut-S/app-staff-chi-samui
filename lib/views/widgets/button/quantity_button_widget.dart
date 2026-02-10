import 'package:flutter/material.dart';

class QuantityButton extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback onPressed;
  final bool hasDecoration;
  final Color backgroundColor;
  final Color iconColor;

  const QuantityButton({
    Key? key,
    required this.icon,
    required this.iconSize,
    required this.onPressed,
    this.hasDecoration = true,
    this.backgroundColor = Colors.transparent,
    this.iconColor = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        decoration: hasDecoration
            ? BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
              )
            : null,
        alignment: Alignment.center,
        width: iconSize,
        height: iconSize,
        child: Icon(
          icon,
          color: iconColor,
          size: iconSize,
        ),
      ),
    );
  }
}
