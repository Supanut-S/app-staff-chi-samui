import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class KitchenOrderImageGenerator {
  static Future<ui.Image> createOrderImage(List<Map<String, dynamic>> items,
      String tableId, DateTime orderTime, String sendBy) async {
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
    yOffset = _drawHeader(canvas, size, textPainter, yOffset, tableId,
        orderTime, textColor, sendBy);
    yOffset += 30;
    yOffset = _drawDashedLine(canvas, size, yOffset);
    yOffset += 20;
    yOffset = _drawItems(canvas, size, textPainter, yOffset, items, textColor);
    yOffset += 20;
    yOffset = _drawDashedLine(canvas, size, yOffset);
    yOffset += 20;
    yOffset = _drawFooter(canvas, size, textPainter, yOffset, textColor);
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
      DateTime orderTime,
      Color textColor,
      String sendBy) {
    textPainter
      ..text = TextSpan(
        text: 'send_order'.tr,
        style: TextStyle(
            fontSize: 40, fontWeight: FontWeight.bold, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += 60;

    textPainter
      ..text = TextSpan(
        text: '${'table'.tr}: $tableId',
        style: TextStyle(fontSize: 30, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += 50;
    textPainter
      ..text = TextSpan(
        text: '${'send_by'.tr}: $sendBy',
        style: TextStyle(fontSize: 30, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += 50;

    textPainter
      ..text = TextSpan(
        text:
            '${'days'.tr}: ${DateFormat('dd/MM/yyyy HH:mm').format(orderTime)}',
        style: TextStyle(fontSize: 30, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += 20;

    return yOffset;
  }

  static double _drawItems(Canvas canvas, Size size, TextPainter textPainter,
      double yOffset, List<Map<String, dynamic>> items, Color textColor) {
    final double nameWidth = size.width * 0.7;
    final double quantityWidth = size.width * 0.3;

    // Draw headers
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

    yOffset += 40;

    for (var item in items) {
      double itemYOffset = yOffset;

      // Draw item name
      textPainter
        ..text = TextSpan(
          text: '${item['name']}',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: nameWidth - 20);
      textPainter.paint(canvas, Offset(20, itemYOffset));

      // Draw quantity
      textPainter
        ..text = TextSpan(
          text: 'x${item['quantity']}',
          style: TextStyle(fontSize: 25, color: textColor),
        )
        ..layout(maxWidth: quantityWidth);
      quantityX = nameWidth + (quantityWidth - textPainter.width) / 2;
      textPainter.paint(canvas, Offset(quantityX, itemYOffset));

      yOffset += 30;

      if (item['remark'] != null && item['remark'].isNotEmpty) {
        List<String> remarkLines = item['remark'].split('+');
        for (String line in remarkLines) {
          if (line.trim().isNotEmpty) {
            textPainter
              ..text = TextSpan(
                text: ' +${line.trim()}',
                style: TextStyle(
                    fontSize: 25,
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

  static double _drawFooter(Canvas canvas, Size size, TextPainter textPainter,
      double yOffset, Color textColor) {
    textPainter
      ..text = TextSpan(
        text: 'check_order'.tr,
        style: TextStyle(fontSize: 25, color: textColor),
      )
      ..layout();
    textPainter.paint(
        canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += 40;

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
}
