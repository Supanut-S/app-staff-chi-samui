import 'package:image/image.dart' as img;

class ImageProcessor {
  static img.Image cropWhiteSpace(img.Image image) {
    int topCrop = 0;
    int bottomCrop = image.height - 1;
    int leftCrop = 0;
    int rightCrop = image.width - 1;

    for (int y = 0; y < image.height; y++) {
      if (!_isRowWhite(image, y)) {
        topCrop = y;
        break;
      }
    }

    for (int y = image.height - 1; y >= 0; y--) {
      if (!_isRowWhite(image, y)) {
        bottomCrop = y;
        break;
      }
    }

    for (int x = 0; x < image.width; x++) {
      if (!_isColumnWhite(image, x)) {
        leftCrop = x;
        break;
      }
    }

    for (int x = image.width - 1; x >= 0; x--) {
      if (!_isColumnWhite(image, x)) {
        rightCrop = x;
        break;
      }
    }

    return img.copyCrop(image, leftCrop, topCrop, rightCrop - leftCrop + 1,
        bottomCrop - topCrop + 1);
  }

  static bool _isRowWhite(img.Image image, int y) {
    for (int x = 0; x < image.width; x++) {
      if (!_isWhite(image.getPixel(x, y))) {
        return false;
      }
    }
    return true;
  }

  static bool _isColumnWhite(img.Image image, int x) {
    for (int y = 0; y < image.height; y++) {
      if (!_isWhite(image.getPixel(x, y))) {
        return false;
      }
    }
    return true;
  }

  static bool _isWhite(int color) {
    int r = color >> 16 & 0xFF;
    int g = color >> 8 & 0xFF;
    int b = color & 0xFF;
    return r > 240 && g > 240 && b > 240;
  }
}
