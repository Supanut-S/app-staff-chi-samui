import 'package:app_staff_order_khaothong_hill/controllers/cart_order_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/utils/price_formatter.dart';

class OrderItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final String remarks;
  final String description;
  final int quantity;
  final double price;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showEditIcon;
  final bool showDeleteIcon;
  final CartController cartController;
  final int index;
  final String Function(Object exception, StackTrace? stackTrace)? onImageError;

  const OrderItem({
    Key? key,
    required this.imagePath,
    required this.title,
    required this.remarks,
    required this.description,
    required this.quantity,
    required this.price,
    this.onEdit,
    this.onDelete,
    this.showEditIcon = true,
    this.showDeleteIcon = true,
    required this.cartController,
    required this.index,
    this.onImageError,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment
                .start, // เปลี่ยนเป็น start เพื่อให้จัดตามเนื้อหา
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imagePath.isNotEmpty
                    ? Image.network(
                        imagePath,
                        width: 100,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/thanvasu_logo.png',
                            width: 100,
                            height: 80,
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : Image.asset(
                        'assets/images/thanvasu_logo.png',
                        width: 100,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (description.isNotEmpty) ...[
                        Text(
                          description.replaceAll('+', ''),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        '${'quantity'.tr}: $quantity',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (remarks.isNotEmpty) ...[
                        Text(
                          '${'note'.tr}: ${remarks.startsWith('+') ? remarks.substring(1) : remarks}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                      ],
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      if (showEditIcon)
                        IconButton(
                          icon: const Icon(Icons.edit_outlined,
                              color: Colors.grey, size: 22),
                          onPressed: onEdit,
                        ),
                      if (showDeleteIcon)
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red, size: 22),
                          onPressed: onDelete,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '฿${PriceFormatter.format(price)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
