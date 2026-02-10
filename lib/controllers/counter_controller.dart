import 'package:get/get.dart';

class CounterController extends GetxController {
  final RxList<int> itemCounts = RxList<int>();

  CounterController(int itemsLength) {
    itemCounts.value = List.generate(itemsLength, (index) => 0);
  }

  void reset(int index) {
    if (index >= 0 && index < itemCounts.length) {
      itemCounts[index] = 0;
      update();
    }
  }

  void resetAllCounts() {
    for (int i = 0; i < itemCounts.length; i++) {
      itemCounts[i] = 0;
    }
    update();
  }

  void increment(int index, int itemsLength) {
    if (itemCounts.length != itemsLength) {
      reset(itemsLength);
    }
    if (index >= 0 && index < itemCounts.length) {
      itemCounts[index]++;
    } else {
      itemCounts.add(1);
    }
    update();
  }

  void decrement(int index, int itemsLength) {
    if (itemCounts.length != itemsLength) {
      reset(itemsLength);
    }
    if (index >= 0 && index < itemCounts.length && itemCounts[index] > 0) {
      itemCounts[index]--;
    }
    update();
  }

  int getCount(int index) {
    if (index >= 0 && index < itemCounts.length) {
      return itemCounts[index];
    }
    return 0;
  }
}
