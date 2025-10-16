import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card_scanner/models/business_card.dart';
import 'package:visiting_card_scanner/services/ocr_service.dart';
import 'package:visiting_card_scanner/services/image_service.dart';
import 'package:visiting_card_scanner/utils/text_parser.dart';
import 'package:uuid/uuid.dart';

/// Controller managing image capture, OCR, parsing, and local storage
class CardController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  // Reactive state variables
  Rx<File?> imageFile = Rx<File?>(null);
  RxBool processing = false.obs;
  RxMap<String, dynamic> extracted = <String, dynamic>{}.obs;
  RxList<BusinessCard> savedCards = <BusinessCard>[].obs;

  static const String storageKey = 'saved_business_cards';

  @override
  void onInit() {
    super.onInit();
    loadSavedCards();
  }

  /// Pick image from gallery
  Future<void> pickImageFromGallery() async {
    final XFile? xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (xfile != null) {
      imageFile.value = File(xfile.path);
    }
  }

  /// Capture image using camera
  Future<void> takeImageFromCamera() async {
    final XFile? xfile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (xfile != null) {
      imageFile.value = File(xfile.path);
    }
  }

  /// Run OCR + parsing pipeline
  Future<void> processImage() async {
    final file = imageFile.value;
    if (file == null) {
      Get.snackbar('No image', 'Please pick or capture an image first.');
      return;
    }

    try {
      processing.value = true;

      // Step 1: Crop card region
      final crop = await ImageService.detectCardRegionCrop(file);
      final fileToProcess = crop ?? file;

      // Step 2: Perform OCR
      final text = await OcrService.recognizeTextFromFile(fileToProcess);

      // Step 3: Parse structured info
      final parsed = TextParser.parseBusinessCard(text);

      // Step 4: Save to reactive map
      extracted.assignAll({
        'raw': text,
        'name': parsed['name'] ?? 'Unknown',
        'email': parsed['email'],
        'phone': parsed['phone'],
        'company': parsed['company'],
        'address': parsed['address'],
      });

      // Step 5: Navigate to result page
      Get.toNamed(
        '/result',
        arguments: {...extracted, 'imagePath': fileToProcess.path},
      );
    } catch (e) {
      // Handle errors gracefully
      final msg = e.toString().toLowerCase().contains('blurry')
          ? 'Image seems blurry or dark. Please retake with better lighting.'
          : e.toString().toLowerCase().contains('no readable')
          ? 'No text detected. Try capturing again clearly.'
          : 'Something went wrong: ${e.toString()}';

      Get.snackbar(
        'OCR Error',
        msg,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    } finally {
      processing.value = false;
    }
  }

  /// Save extracted card locally
  Future<void> saveExtracted({String? imagePath}) async {
    if (extracted.isEmpty) {
      Get.snackbar('Nothing to save', 'Run OCR first.');
      return;
    }

    final id = const Uuid().v4();
    final card = BusinessCard(
      id: id,
      name: extracted['name'] ?? 'Unknown',
      company: extracted['company'],
      email: extracted['email'],
      phone: extracted['phone'],
      address: extracted['address'],
      rawText: extracted['raw'],
      imagePath: imagePath,
    );

    savedCards.add(card);
    await persistSavedCards();

    Get.snackbar(
      'Saved successfully',
      'Business card saved locally.',
      icon: const Icon(Icons.check_circle, color: Colors.white),
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
    );
  }

  /// Update extracted field manually
  void updateField(String key, String value) {
    if (extracted.containsKey(key)) {
      extracted[key] = value;
    }
  }

  /// Persist all cards to local storage
  Future<void> persistSavedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final list = savedCards.map((c) => c.toJson()).toList();
    await prefs.setString(storageKey, jsonEncode(list));
  }

  /// Load cards from local storage
  Future<void> loadSavedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        savedCards.value = list.map((e) => BusinessCard.fromJson(e)).toList();
      } catch (_) {
        savedCards.clear();
      }
    }
  }

  /// Delete saved card by ID
  Future<void> deleteCard(String id) async {
    savedCards.removeWhere((c) => c.id == id);
    await persistSavedCards();
    Get.snackbar(
      'Deleted',
      'Card removed',
      icon: const Icon(Icons.delete_forever, color: Colors.white),
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
    );
  }
}
