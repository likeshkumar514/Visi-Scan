import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visiting_card_scanner/controllers/card_controllers.dart';
import 'package:visiting_card_scanner/models/business_card.dart';

/// Main landing page for the Visiting Card Scanner app.
/// Allows users to:
/// - Pick or capture an image of a business card.
/// - Run OCR to extract details.
/// - View saved cards in a bottom sheet.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the controller managing OCR and saved data.
    final CardController ctrl = Get.find<CardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visiting Card Scanner'),
        actions: [
          // 🔽 Saved Cards Button
          IconButton(
            icon: const Icon(Icons.list_alt_rounded),
            tooltip: 'Saved Cards',
            onPressed: () {
              // Display a modal bottom sheet with saved cards
              Get.bottomSheet(
                Obx(() {
                  final cards = ctrl.savedCards;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: SizedBox(
                      height: 400,
                      child: cards.isEmpty
                          // 🕳 Empty state
                          ? const Center(
                              child: Text(
                                'No saved cards yet',
                                style: TextStyle(fontSize: 16),
                              ),
                            )
                          // 📇 Display saved cards list
                          : ListView.builder(
                              itemCount: cards.length,
                              itemBuilder: (c, i) {
                                final BusinessCard card = cards[i];
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ListTile(
                                    // Card thumbnail (image or icon)
                                    leading: card.imagePath != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.file(
                                              File(card.imagePath!),
                                              width: 48,
                                              height: 48,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : const Icon(Icons.badge),

                                    // Display name & one contact field
                                    title: Text(card.name),
                                    subtitle: Text(
                                      card.email ?? card.phone ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    // Delete card icon
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () => ctrl.deleteCard(card.id),
                                    ),

                                    // Open detailed result view
                                    onTap: () {
                                      Get.toNamed(
                                        '/result',
                                        arguments: {
                                          'raw': card.rawText,
                                          'name': card.name,
                                          'email': card.email,
                                          'phone': card.phone,
                                          'company': card.company,
                                          'address': card.address,
                                          'imagePath': card.imagePath,
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),

      // 🧱 Main Body
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          final file = ctrl.imageFile.value;
          return Column(
            children: [
              // 🖼 Image display or placeholder
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.1),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  // Placeholder when no image is picked
                  child: file == null
                      ? Column(
                          key: const ValueKey('empty'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.crop_free,
                              size: 100,
                              color: Colors.indigo.shade100,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Pick or capture a visiting card image',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        )
                      // Display selected image
                      : ClipRRect(
                          key: const ValueKey('image'),
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(file, fit: BoxFit.cover),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // 🎞 Image picker buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                      onPressed: ctrl.pickImageFromGallery,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Camera'),
                      onPressed: ctrl.takeImageFromCamera,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 🧠 OCR Process Button
              Obx(() {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  child: ElevatedButton.icon(
                    icon: ctrl.processing.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.text_fields_outlined),
                    label: Text(
                      ctrl.processing.value ? 'Processing...' : 'Process (OCR)',
                    ),
                    onPressed: ctrl.processing.value ? null : ctrl.processImage,
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          );
        }),
      ),
    );
  }
}
