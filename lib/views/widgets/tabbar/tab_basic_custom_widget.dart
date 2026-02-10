import 'package:flutter/material.dart';

class CustomTabBasicWidget extends StatelessWidget {
  final TabController tabController;
  final List<String> tabs;
  final List<Widget> tabViews; // เพิ่มบรรทัดนี้

  const CustomTabBasicWidget({
    Key? key,
    required this.tabController,
    required this.tabs,
    required this.tabViews, // เพิ่มบรรทัดนี้
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: tabController,
          tabs: tabs.map((tab) => Tab(text: tab)).toList(),
        ),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: tabViews, // เพิ่มบรรทัดนี้
          ),
        ),
      ],
    );
  }
}
