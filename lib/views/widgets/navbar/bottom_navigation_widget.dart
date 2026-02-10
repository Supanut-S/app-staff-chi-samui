import 'package:flutter/material.dart';

import 'package:app_staff_order_khaothong_hill/views/widgets/colors/thanvasuApp_colors.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final List<BottomNavigationBarItem> items;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final BottomNavigationBarType? type;
  final Color? backgroundColor;

  CustomBottomNavigationBar({
    Key? key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.items,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.type = BottomNavigationBarType.fixed,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: type,
      backgroundColor: backgroundColor ?? Colors.white,
      items: items,
      currentIndex: selectedIndex,
      selectedItemColor: selectedItemColor ?? AppColors.navi,
      unselectedItemColor: unselectedItemColor ?? Colors.grey.shade600,
      onTap: onItemTapped,
    );
  }
}
