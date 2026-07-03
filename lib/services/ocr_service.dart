import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class OCRService {
  final String esp32Url = "http://192.168.1.50/capture";

  // ── ESP32-CAM capture ──────────────────────────────────────────────────────
  Future<String> captureAndExtractText() async {
    try {
      final response = await http.get(Uri.parse(esp32Url));

      if (response.statusCode != 200) {
        print("❌ Failed to fetch image");
        return "";
      }

      final rawImage = img.decodeImage(response.bodyBytes);
      if (rawImage == null) {
        print("❌ Failed to decode image");
        return "";
      }

      final grayscale = img.grayscale(rawImage);
      final contrasted = img.adjustColor(grayscale, contrast: 1.8, brightness: 1.2);
      final sharpened = img.convolution(
        contrasted,
        filter: [0, -1, 0, -1, 5, -1, 0, -1, 0],
        div: 1,
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/esp32_processed.jpg');
      await file.writeAsBytes(img.encodeJpg(sharpened, quality: 100));

      print("✅ Image preprocessed successfully");
      return await _runOcr(file);
    } catch (e) {
      print("❌ ERROR: $e");
      return "";
    }
  }

  // ── Mobile camera capture (demo mode) ─────────────────────────────────────
  Future<String> captureFromMobileCamera() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 100,
      );

      if (pickedFile == null) {
        print("❌ No image picked");
        return "";
      }

      final file = File(pickedFile.path);
      final bytes = await file.readAsBytes();

      final rawImage = img.decodeImage(bytes);
      if (rawImage == null) {
        print("❌ Failed to decode mobile image");
        return "";
      }

      // Same preprocessing as ESP32 for consistency
      final grayscale = img.grayscale(rawImage);
      final contrasted = img.adjustColor(grayscale, contrast: 1.8, brightness: 1.2);
      final sharpened = img.convolution(
        contrasted,
        filter: [0, -1, 0, -1, 5, -1, 0, -1, 0],
        div: 1,
      );

      final dir = await getTemporaryDirectory();
      final processedFile = File('${dir.path}/mobile_processed.jpg');
      await processedFile.writeAsBytes(img.encodeJpg(sharpened, quality: 100));

      print("✅ Mobile image preprocessed");
      return await _runOcr(processedFile);
    } catch (e) {
      print("❌ Mobile camera ERROR: $e");
      return "";
    }
  }

  // ── Shared OCR logic ───────────────────────────────────────────────────────
  Future<String> _runOcr(File file) async {
    try {
      final inputImage = InputImage.fromFile(file);
      final textRecognizer = TextRecognizer();
      final recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();
      print("✅ OCR TEXT: ${recognizedText.text}");
      return recognizedText.text;
    } catch (e) {
      print("❌ OCR ERROR: $e");
      return "";
    }
  }
}