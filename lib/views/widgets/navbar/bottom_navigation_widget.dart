import 'package:flutter/material.dart';

import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';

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
      selectedItemColor:
          selectedItemColor ?? ThanvasuCafe_StaffOrderColors.darkRed.shade50,
      unselectedItemColor: unselectedItemColor ?? Colors.grey,
      onTap: onItemTapped,
    );
  }
}
