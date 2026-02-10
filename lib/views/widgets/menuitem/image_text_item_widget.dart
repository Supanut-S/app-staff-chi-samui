import 'package:flutter/material.dart';

class ImageTextItemWidget extends StatelessWidget {
  final String imagePath;
  final String title;
  final double imageWidth;
  final double imageHeight;
  final double fontSize;
  final FontWeight fontWeight;

  const ImageTextItemWidget({
    Key? key,
    required this.imagePath,
    required this.title,
    this.imageWidth = 50.0,
    this.imageHeight = 50.0,
    this.fontSize = 16.0,
    this.fontWeight = FontWeight.bold,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10.0),
          child: Image.asset(
            imagePath,
            width: imageWidth,
            height: imageHeight,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: fontWeight,
            ),
          ),
        ),
      ],
    );
  }
}
