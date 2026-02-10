import 'package:get/get.dart';

class CustomTabController extends GetxController {
  RxList<String> tabTitles = <String>[].obs;

  void updateTabs(List<String> newTabs) {
    tabTitles.value = newTabs;
  }
}
