import 'package:app_staff_order_khaothong_hill/views/pages/login/login_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/purchase/purchase_order.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/qr/qr_code_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/table/select_table_page.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/cart/cart_order_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/menu/menu_order_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/table/select_store_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/mlp/main_menu_page.dart';
import 'package:app_staff_order_khaothong_hill/views/pages/payment/select_payment_page.dart';

class AppRoutes {
  static final routes = [
    GetPage(name: '/login', page: () => const LoginPage()),
    GetPage(name: '/select-store', page: () => const SelectStorePage()),
    GetPage(name: '/main-menu', page: () => MainMenuPage()),
    GetPage(name: '/card-order', page: () => CartOrderPage()),
    GetPage(name: '/purchase_order', page: () => const PurchaseOrderPage()),
    GetPage(
        name: '/menu-order',
        page: () => MenuOrderPage(
              onChangeSelectedIndex: (int) {},
            )),
    GetPage(name: '/select-payment', page: () => SelectPaymentPage()),
    GetPage(name: '/select-table', page: () => const SelectTablePage()),
    GetPage(name: '/qrcode', page: () => QRCodePage()),
  ];
}
