import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:qr/qr.dart';

class QRReceiptImageGenerator {
  static Future<ui.Image> createQRReceiptImage(
    String qrCodeData,
    String tableId,
    String tableName,
    String sendBy,
    DateTime currentTime,
    String restNameTH,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final width = 550.0;
    var size = Size(width, 800.0);
    final backgroundPaint = Paint()..color = Colors.white;
    final textColor = Colors.black;
    var yOffset = 40.0;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

    final textPainter = TextPainter(
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.left,
    );

    // Restaurant name
    textPainter
      ..text = TextSpan(
        text: restNameTH.trim(),
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 20;

    // Table info
    textPainter
      ..text = TextSpan(
        text: '${'table'.tr}: ${tableName.isNotEmpty ? tableName : tableId}',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 10;

    // Date and time
    textPainter
      ..text = TextSpan(
        text: '${DateFormat('dd/MM/yyyy HH:mm').format(currentTime)}',
        style: TextStyle(fontSize: 18, color: textColor),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 30;

    // Dashed line
    yOffset = _drawDashedLine(canvas, size, yOffset);
    yOffset += 30;

    // QR Code title
    textPainter
      ..text = TextSpan(
        text: 'scan_qr_code'.tr,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 30;

    // QR Code
    yOffset = await _drawQRCode(canvas, size, yOffset, qrCodeData);
    yOffset += 40;

    // Thank you message
    textPainter
      ..text = TextSpan(
        text: 'thank'.tr,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      )
      ..layout(maxWidth: size.width);
    textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, yOffset));
    yOffset += textPainter.height + 20;

    size = Size(width, yOffset + 40);
    final picture = recorder.endRecording();
    return picture.toImage(size.width.toInt(), size.height.toInt());
  }

  static Future<double> _drawQRCode(
    Canvas canvas,
    Size size,
    double yOffset,
    String qrCodeData,
  ) async {
    try {
      final qrSize = 280.0;
      final qrX = (size.width - qrSize) / 2;

      final bgPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      final qrRect = Rect.fromLTWH(qrX, yOffset, qrSize, qrSize);
      canvas.drawRect(qrRect, bgPaint);
      canvas.drawRect(qrRect, borderPaint);

      final qrImage = await _generateQRImage(qrCodeData, qrSize - 20);
      if (qrImage != null) {
        canvas.drawImage(qrImage, Offset(qrX + 10, yOffset + 10), Paint());
        return yOffset + qrSize;
      }

      final textPainter = TextPainter(
        text: TextSpan(
          text: 'QR CODE\n$qrCodeData',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: qrSize - 40);

      textPainter.paint(
        canvas,
        Offset(
          qrX + (qrSize - textPainter.width) / 2,
          yOffset + (qrSize - textPainter.height) / 2,
        ),
      );

      return yOffset + qrSize;
    } catch (e) {
      print('Error drawing QR code: $e');
      return yOffset + 280;
    }
  }

  static Future<ui.Image?> _generateQRImage(String data, double size) async {
    try {
      final qrCode = QrCode.fromData(
        data: data,
        errorCorrectLevel: QrErrorCorrectLevel.M,
      );

      final qrImage = QrImage(qrCode);

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final qrSize = size;

      final bgPaint = Paint()..color = Colors.white;
      canvas.drawRect(Rect.fromLTWH(0, 0, qrSize, qrSize), bgPaint);

      final blockPaint = Paint()..color = Colors.black;
      final moduleSize = qrSize / qrImage.moduleCount;

      for (int y = 0; y < qrImage.moduleCount; y++) {
        for (int x = 0; x < qrImage.moduleCount; x++) {
          if (qrImage.isDark(y, x)) {
            canvas.drawRect(
              Rect.fromLTWH(
                x * moduleSize,
                y * moduleSize,
                moduleSize,
                moduleSize,
              ),
              blockPaint,
            );
          }
        }
      }

      final picture = recorder.endRecording();
      return await picture.toImage(qrSize.toInt(), qrSize.toInt());
    } catch (e) {
      print('Error generating QR image: $e');
      return null;
    }
  }

  static double _drawDashedLine(Canvas canvas, Size size, double yOffset) {
    final Paint paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;
    const double dashWidth = 15;
    const double dashSpace = 8;
    double startX = 40;
    final double endX = size.width - 40;

    while (startX < endX) {
      canvas.drawLine(Offset(startX, yOffset), Offset(startX + dashWidth, yOffset), paint);
      startX += dashWidth + dashSpace;
    }

    return yOffset + 10;
  }
}
