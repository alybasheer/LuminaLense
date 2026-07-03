import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translator/translator.dart';

import '../services/ocr_service.dart';

class TranslationViewModel extends ChangeNotifier {
  String selectedLanguage = "en";
  String capturedText = "";
  String translatedText = "";
  bool isProcessing = false;
  String? error;

  static const String _langKey = 'default_language';

  final FlutterTts _flutterTts = FlutterTts();
  final GoogleTranslator _translator = GoogleTranslator();
  final OCRService ocrService = OCRService();

  TranslationViewModel() {
    _loadSavedLanguage();
  }

  // ── Load saved language on startup ─────────────────────────────────────────
  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_langKey) ?? 'en';
    selectedLanguage = savedLang;
    notifyListeners();
  }

  void changeLanguage(String lang) {
    selectedLanguage = lang;
    notifyListeners();
  }

  void setProcessing(bool value) {
    isProcessing = value;
    notifyListeners();
  }

  // ── OCR text cleanup ───────────────────────────────────────────────────────
  String _cleanOcrText(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.length > 2)
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[^\x00-\x7F\u0600-\u06FF\s]'), '')
        .trim();
  }

  // ── Capture + OCR + Translate ──────────────────────────────────────────────
  Future<void> captureAndTranslate({bool demoMode = false}) async {
    try {
      isProcessing = true;
      error = null;
      notifyListeners();

      // STEP 1: Capture image & run OCR
      final String rawText;
      if (demoMode) {
        rawText = await ocrService.captureFromMobileCamera();
      } else {
        rawText = await ocrService.captureAndExtractText();
      }
      print("Raw OCR Text: $rawText");

      // STEP 2: Clean OCR output
      capturedText = _cleanOcrText(rawText);
      print("Cleaned Text: $capturedText");

      if (capturedText.isEmpty) {
        error = demoMode
            ? "No text detected. Point the camera at printed text and try again."
            : "No text detected. Try holding the ESP32-CAM closer.";
        translatedText = "";
        notifyListeners();
        return;
      }

      // STEP 3: Translate
      final translation = await _translator.translate(
        capturedText,
        from: 'auto',
        to: selectedLanguage,
      );

      translatedText = translation.toString();
      notifyListeners();
    } catch (e) {
      error = "Error: $e";
      print("Capture/Translate error: $e");
      notifyListeners();
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  // ── Manual re-translate ────────────────────────────────────────────────────
  Future<void> translateCapturedText() async {
    if (capturedText.isEmpty) return;

    setProcessing(true);
    error = null;

    try {
      final translation = await _translator.translate(
        capturedText,
        from: 'auto',
        to: selectedLanguage,
      );

      translatedText = translation.toString();
      notifyListeners();
    } catch (e) {
      error = "Translation failed: $e";
      print("Translation error: $e");
      notifyListeners();
    } finally {
      setProcessing(false);
    }
  }

  // ── Text-to-Speech ─────────────────────────────────────────────────────────
  Future<void> speak() async {
    if (translatedText.isEmpty) {
      error = "No text to speak";
      notifyListeners();
      return;
    }

    try {
      final ttsLanguage = {
        'ur': 'ur-PK',
        'de': 'de-DE',
        'es': 'es-ES',
        'fr': 'fr-FR',
        'ar': 'ar-SA',
        'zh': 'zh-CN',
        'hi': 'hi-IN',
        'ja': 'ja-JP',
        'ko': 'ko-KR',
        'pt': 'pt-PT',
        'ru': 'ru-RU',
        'tr': 'tr-TR',
        'it': 'it-IT',
        'nl': 'nl-NL',
      }[selectedLanguage] ?? 'en-US';

      await _flutterTts.setLanguage(ttsLanguage);
      await _flutterTts.speak(translatedText);
    } catch (e) {
      error = "Speech error: $e";
      print("TTS error: $e");
      notifyListeners();
    }
  }
}