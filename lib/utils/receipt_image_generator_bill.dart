import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ReceiptImageGenerator {
  static final NumberFormat _numberFormat = NumberFormat('#,##0.00', 'en_US');
  static Future<ui.Image> createReceiptImage(
      List<Map<String, dynamic>> items,
      double total,
      double subtotal,
      String tableId,
      String sendBy,
      DateTime orderTime,
      String restNameTH,
      String restAddr1TH,
      String restAddr2TH,
      String restTel,
      String restTaxID,
      String restLine2,
      String facebook,
      String instagram,
      String line,
      String trnId,
      double discount,
      double serviceCharge,
      double amountBFVAT,
      double vat,
      double totalSales,
      double rounding,
      String paymentMethod,
      double? receivedAmount,
      double? changeAmount,
      bool isPrintBill) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final width = 550.0;
    var size = Size(width, 2000.0);
    final backgroundPaint = Paint()..color = Colors.white;
    final textColor = Colors.black;
    var yOffset = 40.0;
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

    final textPainter = TextPainter(
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.left,
    );
    yOffset = _drawHeader(
        canvas,
        size,
        textPainter,
        yOffset,
        tableId,
        sendBy,
        orderTime,
        textColor,
        restNameTH,
        restAddr1TH,
        restAddr2TH,
        restTel,
        restTaxID);
    yOffset = _drawDashedLine(canvas, size, yOffset);
    yOffset += 20;
    yOffset = _drawItems(canvas, size, textPainter, yOffset, items, textColor);
    yOffset += 20;
    yOffset = _drawDashedLine(canvas, size, yOffset);
    yOffset += 20;
    yOffset = _drawTotal(
        canvas,
        size,
        textPainter,
        yOffset,
        total,
        subtotal,
        discount,
        serviceCharge,
        amountBFVAT,
        vat,
        totalSales,
        rounding,
        textColor);
    yOffset = _drawDashedLine(canvas, size, yOffset);
    yOffset += 20;
    yOffset = _drawFooter(
        canvas,
        size,
        textPainter,
        yOffset,
        textColor,
        restLine2,
        trnId,
        paymentMethod,
        receivedAmount,
        changeAmount,
        isPrintBill);
    yOffset += 20;
    yOffset = await _drawSocialMediaLogos(canvas, size, textPainter, yOffset,
        textColor, facebook, instagram, line, isPrintBill);
    size = Size(width, yOffset + 40);

    final picture = recorder.endRecording();
    return picture.toImage(size.width.toInt(), size.height.toInt());
  }

  static double _drawHeader(
    Canvas canvas,
    Size size,
    TextPainter textPainter,
    double yOffset,
    String tableId,
    String sendBy,
    DateTime orderTime,
    Color textColor,
    String restNameTH,
    String restAddr1TH,
    String restAddr2TH,
    String restTel,
    String restTaxID,
  ) {
    textPainter
      ..text = TextSpan(
        text: restNameTH.trim(),
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 5;
    textPainter
      ..text = TextSpan(
        text: restAddr1TH.trim(),
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 5;
    textPainter
      ..text = TextSpan(
        text: restAddr2TH.trim(),
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 10;
    textPainter
      ..text = TextSpan(
        text: 'Tel: $restTel',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 10;
    textPainter
      ..text = TextSpan(
        text: restTaxID,
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 10;
    textPainter
      ..text = TextSpan(
        children: [
          TextSpan(
            text: '${'table'.tr}: $tableId',
            style: TextStyle(fontSize: 25, color: textColor),
          ),
          TextSpan(
            text: '  ${'send_by'.tr}: $sendBy',
            style: TextStyle(fontSize: 25, color: textColor),
          ),
        ],
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 10;
    textPainter
      ..text = TextSpan(
        text:
            '${'days'.tr}: ${DateFormat('dd/MM/yyyy HH:mm').format(orderTime)}',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 10;
    canvas.drawLine(Offset(20, yOffset), Offset(size.width - 20, yOffset),
        Paint()..color = textColor);
    yOffset += 20;

    return yOffset;
  }

  static double _drawItems(Canvas canvas, Size size, TextPainter textPainter,
      double yOffset, List<Map<String, dynamic>> items, Color textColor) {
    final double nameWidth = size.width * 0.5;
    final double quantityWidth = size.width * 0.2;
    final double priceWidth = size.width * 0.3;
    textPainter
      ..text = TextSpan(
        text: 'menu_order'.tr,
        style: TextStyle(
            fontSize: 25, fontWeight: FontWeight.bold, color: textColor),
      )
      ..layout(maxWidth: nameWidth);
    textPainter.paint(canvas, Offset(20, yOffset));

    textPainter
      ..text = TextSpan(
        text: 'unit'.tr,
        style: TextStyle(
            fontSize: 25, fontWeight: FontWeight.bold, color: textColor),
      )
      ..layout(maxWidth: quantityWidth);
    double quantityX = nameWidth + (quantityWidth - textPainter.width) / 2;
    textPainter.paint(canvas, Offset(quantityX, yOffset));

    textPainter
      ..text = TextSpan(
        text: 'subtotal'.tr,
        style: TextStyle(
            fontSize: 25, fontWeight: FontWeight.bold, color: textColor),
      )
      ..layout(maxWidth: priceWidth);
    double priceX =
        nameWidth + quantityWidth + (priceWidth - textPainter.width) / 2;
    textPainter.paint(canvas, Offset(priceX, yOffset));
    yOffset += 40;

    for (var item in items) {
      double itemYOffset = yOffset;
      String itemName = '${item['name']}'.replaceAll('|', '');

      textPainter
        ..text = TextSpan(
          text: itemName,
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: nameWidth - 20);

      double nameHeight = textPainter.height;
      textPainter.paint(canvas, Offset(20, itemYOffset));

      textPainter
        ..text = TextSpan(
          text: 'x${item['quantity']}',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: quantityWidth);
      double quantityX = nameWidth + (quantityWidth - textPainter.width) / 2;
      textPainter.paint(canvas, Offset(quantityX, itemYOffset));

      textPainter
        ..text = TextSpan(
          text: '${_numberFormat.format(item['price'])}',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: priceWidth);
      double priceX =
          nameWidth + quantityWidth + (priceWidth - textPainter.width) / 2;
      textPainter.paint(canvas, Offset(priceX, itemYOffset));

      yOffset += nameHeight;

      if (item['remark'] != null && item['remark'].isNotEmpty) {
        List<String> remarkLines = item['remark'].split('+');
        for (String line in remarkLines) {
          if (line.trim().isNotEmpty) {
            textPainter
              ..text = TextSpan(
                text: ' +${line.trim()}',
                style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    color: textColor),
              )
              ..layout(maxWidth: size.width - 40);
            textPainter.paint(canvas, Offset(40, yOffset)); // Indented remark
            yOffset += 30;
          }
        }
      }
    }

    return yOffset;
  }

  static double _drawTotal(
      Canvas canvas,
      Size size,
      TextPainter textPainter,
      double yOffset,
      double total,
      double subtotal,
      double discount,
      double serviceCharge,
      double amountBFVAT,
      double vat,
      double totalSales,
      double rounding,
      Color textColor) {
    textPainter
      ..text = TextSpan(
        text: '${'subtotal'.tr}:',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(canvas, Offset(20, yOffset));

    textPainter
      ..text = TextSpan(
        text: '${_numberFormat.format(subtotal)} ${'baht'.tr}',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(
        canvas, Offset(size.width - 20 - textPainter.width, yOffset));
    yOffset += 40;

    textPainter
      ..text = TextSpan(
        text: '${'serviceCharge'.tr} 10%:',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(canvas, Offset(20, yOffset));

    textPainter
      ..text = TextSpan(
        text: '${_numberFormat.format(serviceCharge)} ${'baht'.tr}',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(
        canvas, Offset(size.width - 20 - textPainter.width, yOffset));
    yOffset += 40;

    textPainter
      ..text = TextSpan(
        text: '${'amountbeforevat'.tr} 7%:',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(canvas, Offset(20, yOffset));

    textPainter
      ..text = TextSpan(
        text: '${_numberFormat.format(totalSales)} ${'baht'.tr}',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(
        canvas, Offset(size.width - 20 - textPainter.width, yOffset));
    yOffset += 40;

    textPainter
      ..text = TextSpan(
        text: '${'vat'.tr} 7%:',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(canvas, Offset(20, yOffset));

    textPainter
      ..text = TextSpan(
        text: '${_numberFormat.format(vat)} ${'baht'.tr}',
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(
        canvas, Offset(size.width - 20 - textPainter.width, yOffset));
    yOffset += 40;

    // Draw Rounding
    if (rounding != 0) {
      textPainter
        ..text = TextSpan(
          text: '${'rounding'.tr}:',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout();
      textPainter.paint(canvas, Offset(20, yOffset));

      textPainter
        ..text = TextSpan(
          text: '${_numberFormat.format(rounding)} ${'baht'.tr}',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout();
      textPainter.paint(
          canvas, Offset(size.width - 20 - textPainter.width, yOffset));
      yOffset += 50;
    }

    // Draw Total (moved to the bottom)
    textPainter
      ..text = TextSpan(
        text: 'totle'.tr,
        style: TextStyle(
            fontSize: 30, fontWeight: FontWeight.bold, color: textColor),
      )
      ..layout();
    textPainter.paint(canvas, Offset(20, yOffset));

    textPainter
      ..text = TextSpan(
        text: '${_numberFormat.format(total)} ${'baht'.tr}',
        style: TextStyle(
            fontSize: 25, fontWeight: FontWeight.bold, color: textColor),
      )
      ..layout();
    textPainter.paint(
        canvas, Offset(size.width - 20 - textPainter.width, yOffset));
    yOffset += 40;

    return yOffset;
  }

  static double _drawFooter(
      Canvas canvas,
      Size size,
      TextPainter textPainter,
      double yOffset,
      Color textColor,
      String restLine2,
      String trnId,
      String paymentMethod,
      double? receivedAmount,
      double? changeAmount,
      bool isPrintBill) {
    if (isPrintBill) {
      textPainter
        ..text = TextSpan(
          text: '${'trdid'.tr}: #$trnId',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: size.width);
      textPainter.paint(
          canvas, Offset((size.width - textPainter.width) / 2, yOffset));
      yOffset += textPainter.height + 20;

      textPainter
        ..text = TextSpan(
          text: '${'payment_by'.tr}: $paymentMethod',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: size.width);
      textPainter.paint(
          canvas, Offset((size.width - textPainter.width) / 2, yOffset));
      yOffset += textPainter.height + 20;

      if (receivedAmount != null) {
        textPainter
          ..text = TextSpan(
            text:
                '${'amount_received'.tr}: ${_numberFormat.format(receivedAmount)} ${'baht'.tr}',
            style: TextStyle(fontSize: 25, color: textColor),
          )
          ..layout(maxWidth: size.width);
        textPainter.paint(
            canvas, Offset((size.width - textPainter.width) / 2, yOffset));
        yOffset += textPainter.height + 20;
      }

      if (changeAmount != null) {
        textPainter
          ..text = TextSpan(
            text:
                '${'amount_to_be_changed'.tr}: ${_numberFormat.format(changeAmount)} ${'baht'.tr}',
            style: TextStyle(fontSize: 25, color: textColor),
          )
          ..layout(maxWidth: size.width);
        textPainter.paint(
            canvas, Offset((size.width - textPainter.width) / 2, yOffset));
        yOffset += textPainter.height + 20;
      }

      textPainter
        ..text = TextSpan(
          text: restLine2,
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: size.width);
      textPainter.paint(
          canvas, Offset((size.width - textPainter.width) / 2, yOffset));
      yOffset += textPainter.height + 20;

      textPainter
        ..text = TextSpan(
          text: 'thank'.tr,
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout();
      textPainter.paint(
          canvas, Offset((size.width - textPainter.width) / 2, yOffset));
      yOffset += 40;

      return yOffset;
    } else {
      textPainter
        ..text = TextSpan(
          text: 'bill'.tr,
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout();
      textPainter.paint(
          canvas, Offset((size.width - textPainter.width) / 2, yOffset));
      yOffset += 40;
    }

    return yOffset;
  }

  static double _drawDashedLine(Canvas canvas, Size size, double yOffset) {
    final Paint paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;
    const double dashWidth = 10;
    const double dashSpace = 5;
    double startX = 20;
    final double endX = size.width - 20;

    while (startX < endX) {
      canvas.drawLine(
          Offset(startX, yOffset), Offset(startX + dashWidth, yOffset), paint);
      startX += dashWidth + dashSpace;
    }

    return yOffset;
  }

  static Future<double> _drawSocialMediaLogos(
      Canvas canvas,
      Size size,
      TextPainter textPainter,
      double yOffset,
      Color textColor,
      String facebook,
      String instagram,
      String line,
      bool isPrintBill) async {
    const double iconSize = 30;
    const double spacing = 15;
    List<Map<String, String>> socialMediaItems = [];
    if (isPrintBill) {
      if (facebook.isNotEmpty) {
        socialMediaItems
            .add({'icon': 'assets/images/facebook.png', 'text': facebook});
      }
      if (instagram.isNotEmpty) {
        socialMediaItems
            .add({'icon': 'assets/images/instagrams.png', 'text': instagram});
      }
      if (line.isNotEmpty) {
        socialMediaItems.add({'icon': 'assets/images/line.png', 'text': line});
      }
      if (socialMediaItems.isEmpty) {
        return yOffset;
      }
      double maxTextWidth = 0;
      for (var item in socialMediaItems) {
        textPainter
          ..text = TextSpan(
              text: item['text'],
              style: TextStyle(fontSize: 20, color: textColor))
          ..layout(maxWidth: size.width - iconSize - spacing - 80);
        if (textPainter.width > maxTextWidth) {
          maxTextWidth = textPainter.width;
        }
      }

      final double totalWidth = iconSize + spacing + maxTextWidth;
      final double startX = (size.width - totalWidth) / 2;

      for (var item in socialMediaItems) {
        yOffset = await _drawSocialMediaItem(
            canvas,
            size,
            textPainter,
            item['icon']!,
            item['text']!,
            yOffset,
            iconSize,
            spacing,
            textColor,
            startX,
            maxTextWidth);
        yOffset += spacing;
      }
    }

    return yOffset;
  }

  static Future<double> _drawSocialMediaItem(
      Canvas canvas,
      Size size,
      TextPainter textPainter,
      String iconPath,
      String text,
      double yOffset,
      double iconSize,
      double spacing,
      Color textColor,
      double startX,
      double maxTextWidth) async {
    try {
      final icon = await _loadIcon(iconPath);

      textPainter
        ..text = TextSpan(
          text: text,
          style: TextStyle(fontSize: 20, color: textColor),
        )
        ..layout(maxWidth: maxTextWidth);

      canvas.drawImage(icon, Offset(startX, yOffset), Paint());
      textPainter.paint(
          canvas,
          Offset(startX + iconSize + spacing,
              yOffset + (iconSize - textPainter.height) / 2));

      return yOffset + iconSize;
    } catch (e) {
      print('Failed to load icon: $iconPath. Using text only.');
      textPainter
        ..text = TextSpan(
          text: text,
          style: TextStyle(fontSize: 20, color: textColor),
        )
        ..layout(maxWidth: maxTextWidth);

      textPainter.paint(canvas, Offset(startX + iconSize + spacing, yOffset));

      return yOffset + textPainter.height;
    }
  }

  static Future<ui.Image> _loadIcon(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();
    final codec = await ui.instantiateImageCodec(bytes,
        targetWidth: 30, targetHeight: 30);
    final frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }
}
