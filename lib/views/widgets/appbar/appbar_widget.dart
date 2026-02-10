import 'package:ThanvasuCafe_StaffOrder/controllers/cart_order_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/language_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/controllers/notification_controller.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:get_storage/get_storage.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? subtitle;
  final bool showBackButton;
  final bool notification;
  final bool showLogout;
  final bool showqrcode;
  final bool showTitle;
  final bool showLanguage;
  final double? fontSize;
  final Color? backButtonColor;
  final int notificationIndex;
  final VoidCallback? onBackPressed;
  final NotificationController? notificationController;

  const CustomAppBar({
    Key? key,
    this.title,
    this.subtitle,
    this.fontSize,
    this.showLogout = false,
    this.showqrcode = false,
    this.notification = false,
    this.showBackButton = true,
    this.showTitle = true,
    this.showLanguage = true,
    this.backButtonColor,
    this.notificationIndex = 0,
    this.notificationController,
    this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final LanguageController languageController =
        Get.find<LanguageController>();

    return AppBar(
      backgroundColor: ThanvasuCafe_StaffOrderColors.darkRed.shade50,
      automaticallyImplyLeading: showBackButton,
      leading: showBackButton
          ? Padding(
              padding: const EdgeInsets.only(top: 0.0),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: backButtonColor ?? Colors.white,
                ),
                onPressed: () {
                  if (onBackPressed != null) {
                    onBackPressed!();
                  } else {
                    Get.back();
                  }
                },
              ),
            )
          : null,
      title: Row(
        children: [
          if (showTitle && title != null)
            Expanded(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 0.0),
                  child: Text(
                    title!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize ?? 25.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          if (subtitle != null)
            Expanded(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 0.0),
                  child: Text(
                    'table'.tr + ' ' + subtitle!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize ?? 18.0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      actions: [
        if (showLanguage)
          Obx(() => PopupMenuButton<String>(
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.language, color: Colors.white, size: 20),
                    SizedBox(width: 4),
                    Text(
                      languageController.isThaiLanguage() ? 'TH' : 'EN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                onSelected: (String value) {
                  languageController.changeLanguage(value);
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'th_TH',
                    child: Row(
                      children: [
                        Text('🇹🇭'),
                        SizedBox(width: 8),
                        Text('ไทย'),
                        if (languageController.isThaiLanguage())
                          Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(Icons.check,
                                color: Colors.green, size: 16),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'en_US',
                    child: Row(
                      children: [
                        Text('🇺🇸'),
                        SizedBox(width: 8),
                        Text('English'),
                        if (languageController.isEnglishLanguage())
                          Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(Icons.check,
                                color: Colors.green, size: 16),
                          ),
                      ],
                    ),
                  ),
                ],
              )),
        if (showqrcode)
          IconButton(
            icon: Icon(Icons.qr_code, color: Colors.white),
            onPressed: () {
              Get.toNamed('/qrcode');
            },
          ),
        if (showLogout)
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              final cartController = Get.find<CartController>();
              cartController.cartItems.clear();
              cartController.cartQuantities.clear();
              cartController.cartOptions.clear();
              cartController.cartPrices.clear();
              cartController.cartRemarks.clear();
              final storage = GetStorage();
              storage.remove('accessToken');
              storage.remove('userData');
              Get.offAllNamed('/login');
            },
          ),
        if (notification)
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.yellow),
                onPressed: () {},
              ),
              Obx(() {
                final count =
                    notificationController?.getNotificationCountForPage(
                            notificationIndex.toString()) ??
                        0;
                return count > 0
                    ? Positioned(
                        top: 9,
                        right: 9,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 14,
                            minHeight: 14,
                          ),
                          child: Text(
                            '$count'.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : SizedBox.shrink();
              }),
            ],
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
