import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img_pkg;

/// Performs OCR using Google ML Kit with auto-rotation correction
class OcrService {
  static Future<String> recognizeTextFromFile(File file) async {
    try {
      // Fix EXIF rotation
      final correctedFile = await _fixImageOrientation(file);

      // OCR processing
      final inputImage = InputImage.fromFile(correctedFile);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final result = await recognizer.processImage(inputImage);
      await recognizer.close();

      // Merge all lines into readable text
      final buffer = StringBuffer();
      for (final block in result.blocks) {
        for (final line in block.lines) {
          buffer.writeln(line.text);
        }
      }

      final text = buffer.toString().trim();
      if (text.isEmpty) throw Exception("No readable text found.");

      return text;
    } on FileSystemException {
      throw Exception("Image file not accessible. Try another image.");
    } catch (e) {
      throw Exception("OCR failed: ${e.toString()}");
    }
  }

  /// Correct EXIF orientation
  static Future<File> _fixImageOrientation(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img_pkg.decodeImage(bytes);
      if (image == null) return file;

      final fixedImage = img_pkg.bakeOrientation(image);
      final tempDir = Directory.systemTemp;
      final path =
          '${tempDir.path}/fixed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final corrected = File(path);
      await corrected.writeAsBytes(img_pkg.encodeJpg(fixedImage, quality: 90));
      return corrected;
    } catch (_) {
      return file;
    }
  }
}
