import 'package:get/get.dart';

class NotificationController extends GetxController {
  RxMap<String, int> pageNotificationCounts = <String, int>{}.obs;

  void updateNotificationCountForPage(String pageKey, int count) {
    pageNotificationCounts[pageKey] = count;
    pageNotificationCounts.refresh();
    update();
  }

  int getNotificationCountForPage(String pageKey) {
    return pageNotificationCounts[pageKey] ?? 0;
  }

  @override
  void onInit() {
    super.onInit();
  }
}
