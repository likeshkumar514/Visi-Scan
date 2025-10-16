import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visiting_card_scanner/controllers/card_controllers.dart';

/// Displays the OCR-extracted results from a scanned business card.
/// Users can:
/// - Review extracted information.
/// - Edit fields (like name).
/// - Save the card locally.
class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final CardController ctrl = Get.find<CardController>();
    final Map<String, dynamic> args = Get.arguments ?? {};

    // Extract arguments passed from OCR process
    final imagePath = args['imagePath'];

    // Initialize controller’s reactive map with current extracted data
    ctrl.extracted.assignAll({
      'name': args['name'] ?? 'Unknown',
      'email': args['email'],
      'phone': args['phone'],
      'company': args['company'],
      'address': args['address'],
      'raw': args['raw'],
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Extracted Details')),

      // Observe changes to reactive fields
      body: Obx(() {
        final extracted = ctrl.extracted;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 🖼 Show card image if available
              if (imagePath != null)
                Hero(
                  tag: imagePath,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(imagePath),
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // 🧾 Display extracted info fields
              Expanded(
                child: ListView(
                  children: [
                    _infoTile(Icons.person, extracted['name'], 'Name'),
                    if (extracted['company'] != null &&
                        extracted['company'].toString().isNotEmpty)
                      _infoTile(
                        Icons.business_center,
                        extracted['company'],
                        'Company',
                      ),
                    if (extracted['email'] != null &&
                        extracted['email'].toString().isNotEmpty)
                      _infoTile(
                        Icons.email_outlined,
                        extracted['email'],
                        'Email',
                      ),
                    if (extracted['phone'] != null &&
                        extracted['phone'].toString().isNotEmpty)
                      _infoTile(Icons.phone, extracted['phone'], 'Phone'),
                    if (extracted['address'] != null &&
                        extracted['address'].toString().isNotEmpty)
                      _infoTile(
                        Icons.location_on_outlined,
                        extracted['address'],
                        'Address',
                      ),

                    const SizedBox(height: 10),

                    // 🧩 Raw OCR text (expandable)
                    Card(
                      elevation: 1,
                      color: Colors.indigo.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ExpansionTile(
                        leading: const Icon(Icons.text_snippet_outlined),
                        title: const Text('Raw OCR Text'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              extracted['raw'] ?? '',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 💾 Save & Edit Buttons
              Row(
                children: [
                  // Save current extracted details
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                      onPressed: () async {
                        await ctrl.saveExtracted(imagePath: imagePath);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Edit name before saving again
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit & Save'),
                      onPressed: () async {
                        String editedName = extracted['name'];
                        final newName = await Get.dialog<String>(
                          AlertDialog(
                            title: const Text('Edit Name'),
                            content: TextFormField(
                              initialValue: editedName,
                              decoration: const InputDecoration(
                                labelText: 'Name',
                              ),
                              onChanged: (v) => editedName = v,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Get.back(result: editedName),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );

                        // Save after edit
                        if (newName != null && newName.isNotEmpty) {
                          ctrl.extracted['name'] = newName;
                          await ctrl.saveExtracted(imagePath: imagePath);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  /// Helper widget to display a single info field in a card tile format
  Widget _infoTile(IconData icon, String value, String label) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(value, style: const TextStyle(fontSize: 16)),
        subtitle: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
