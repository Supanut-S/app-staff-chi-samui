import 'package:app_staff_order_khaothong_hill/models/tab_model.dart';
import 'package:get/get.dart';

class CustomTabController extends GetxController {
  RxList<TabModel> tabTitles = <TabModel>[].obs;

  void updateTabs(List<TabModel> newTabs) {
    tabTitles.value = newTabs;
  }
}
