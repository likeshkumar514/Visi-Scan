// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:visi_scan/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}


visiting_card_scanner/
│
├── android/
│   └── app/
│       └── src/
│           └── main/
│               └── AndroidManifest.xml       <-- Add permissions here
│
├── ios/
│   └── Runner/
│       └── Info.plist                        <-- Add iOS permissions here
│
├── assets/                                   <-- Optional assets (icons, placeholders, etc.)
│
├── lib/
│   ├── main.dart                             <-- App entry point
│   │
│   ├── routes/
│   │   └── app_pages.dart                    <-- All GetX routes
│   │
│   ├── controllers/                          <-- (Controller Layer - GetX)
│   │   └── card_controller.dart              <-- Handles logic, state & data flow
│   │
│   ├── models/                               <-- (Model Layer)
│   │   └── business_card.dart                <-- Data model for visiting card
│   │
│   ├── services/                             <-- (Service Layer - core logic & helpers)
│   │   ├── ocr_service.dart                  <-- Handles OCR with ML Kit
│   │   └── image_service.dart                <-- Handles image cropping & pre-processing
│   │
│   ├── utils/                                <-- Utility classes/helpers
│   │   └── text_parser.dart                  <-- Parses extracted text into fields
│   │
│   ├── views/                                <-- (View Layer - UI)
│   │   ├── home_view.dart                    <-- Main screen (select/capture/process)
│   │   └── result_view.dart                  <-- Display extracted card details
│   │
│   └── widgets/                              <-- (Optional: custom reusable widgets)
│       └── (empty for now)
│
├── analysis/
│   └── README.txt                            <-- Notes for devs (optional)
│
├── pubspec.yaml                              <-- Dependencies & assets
│
├── README.md                                 <-- Project documentation (optional)
│
└── test/
    └── widget_test.dart                      <-- Default test (optional)
