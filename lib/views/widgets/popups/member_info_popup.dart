import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MemberInfoPopup extends StatefulWidget {
  final String initialValue;

  MemberInfoPopup({Key? key, this.initialValue = ''}) : super(key: key);

  @override
  _MemberInfoPopupState createState() => _MemberInfoPopupState();
}

class _MemberInfoPopupState extends State<MemberInfoPopup> {
  late TextEditingController _memberIdController;

  @override
  void initState() {
    super.initState();
    _memberIdController = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'shipping'.tr,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _memberIdController,
              decoration: InputDecoration(
                labelText: 'shipping_id'.tr,
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _memberIdController.clear();
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Get.back(result: null);
                  },
                  child: Text('cancel'.tr),
                ),
                ElevatedButton(
                  onPressed: () {
                    Get.back(result: _memberIdController.text);
                  },
                  child: Text('ok'.tr),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
