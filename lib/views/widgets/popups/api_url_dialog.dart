import 'package:app_staff_order_khaothong_hill/config/config.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApiUrlDialog extends StatelessWidget {
  ApiUrlDialog({Key? key}) : super(key: key);

  final TextEditingController urlController =
      TextEditingController(text: ApiConfig.baseUrl);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: contentBox(context),
    );
  }

  Widget contentBox(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10.0,
            offset: Offset(0.0, 10.0),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Colors.blue),
              SizedBox(width: 10),
              Text(
                'server_settings'.tr,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            'current_url'.tr,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 8, bottom: 16),
            padding: EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Text(
              ApiConfig.baseUrl,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Colors.blue[800],
                fontFamily: 'monospace',
              ),
            ),
          ),
          Text(
            'enter_server_url'.tr,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          TextField(
            controller: urlController,
            decoration: InputDecoration(
              hintText: 'https://api-example.com/api/v1/',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.blue),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.blue, width: 2),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              prefixIcon: Icon(Icons.link, color: Colors.blue),
            ),
          ),
          SizedBox(height: 24),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    child: Text('cancel'.tr),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                    ),
                    onPressed: () {
                      Get.back();
                    },
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    icon: Icon(Icons.save),
                    label: Text('save'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      final newUrl = urlController.text.trim();
                      if (newUrl.isNotEmpty) {
                        if (!newUrl.startsWith('http://') &&
                            !newUrl.startsWith('https://')) {
                          Get.snackbar(
                            'error'.tr,
                            'url_must_start_with_http'.tr,
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red[100],
                            colorText: Colors.red[800],
                            margin: EdgeInsets.all(8),
                            borderRadius: 8,
                            icon: Icon(Icons.error, color: Colors.red[800]),
                          );
                          return;
                        }

                        final urlToSave =
                            newUrl.endsWith('/') ? newUrl : '$newUrl/';

                        ApiConfig.baseUrl = urlToSave;

                        Get.back();

                        Get.snackbar(
                          'success'.tr,
                          '${'url_changed_to'.tr}: $urlToSave',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.green[100],
                          colorText: Colors.green[800],
                          duration: Duration(seconds: 2),
                          margin: EdgeInsets.all(8),
                          borderRadius: 8,
                          icon: Icon(Icons.check_circle,
                              color: Colors.green[800]),
                        );
                      }
                    },
                  ),
                ],
              ),
              TextButton.icon(
                icon: Icon(Icons.refresh),
                label: Text('reset_to_default'.tr),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.amber[700],
                ),
                onPressed: () {
                  ApiConfig.resetToDefault();

                  Get.back();
                  Get.snackbar(
                    'success'.tr,
                    'reset_server_to_default'.tr,
                    snackPosition: SnackPosition.TOP,
                    backgroundColor: Colors.green[100],
                    colorText: Colors.green[800],
                    duration: Duration(seconds: 2),
                    margin: EdgeInsets.all(8),
                    borderRadius: 8,
                    icon: Icon(Icons.check_circle, color: Colors.green[800]),
                  );
                },
              ),
            ],
          )
        ],
      ),
    );
  }
}
