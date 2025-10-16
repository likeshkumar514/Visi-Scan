import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img_pkg;

/// Handles pre-processing like brightness check & auto-cropping card region
class ImageService {
  /// Try to crop only the card area by detecting text block boundaries
  static Future<File?> detectCardRegionCrop(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final img = img_pkg.decodeImage(bytes);
      if (img == null) throw Exception("Invalid or unsupported image format.");

      // Prevent scanning bad-quality images
      if (!_isImageUsable(img)) {
        throw Exception("Image appears too blurry or dark. Please retake.");
      }

      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(
        InputImage.fromFile(imageFile),
      );
      await recognizer.close();

      if (recognized.blocks.isEmpty) return null;

      // Calculate bounding box around all detected text
      double minX = double.infinity, minY = double.infinity, maxX = 0, maxY = 0;
      for (final block in recognized.blocks) {
        final rect = block.boundingBox;
        if (rect.left < minX) minX = rect.left;
        if (rect.top < minY) minY = rect.top;
        if (rect.right > maxX) maxX = rect.right;
        if (rect.bottom > maxY) maxY = rect.bottom;
      }

      final cropped = img_pkg.copyCrop(
        img,
        x: minX.toInt(),
        y: minY.toInt(),
        width: (maxX - minX).toInt(),
        height: (maxY - minY).toInt(),
      );

      // Save cropped image temporarily
      final dir = await getTemporaryDirectory();
      final path = p.join(
        dir.path,
        'crop_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final outFile = File(path);
      await outFile.writeAsBytes(img_pkg.encodeJpg(cropped, quality: 90));

      return outFile;
    } catch (_) {
      return null;
    }
  }

  /// Rough brightness check to reject too dark or too bright images
  static bool _isImageUsable(img_pkg.Image img) {
    final avgBrightness =
        img.getBytes().fold<int>(0, (sum, v) => sum + v) /
        (img.width * img.height * 4);
    return avgBrightness >= 30 && avgBrightness <= 230;
  }
}
