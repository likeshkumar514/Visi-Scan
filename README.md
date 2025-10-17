
# 📇 Visiting Card Scanner — Documentation

## 🧭 Overview
Visiting Card Scanner is a Flutter mobile application designed to capture, analyze, and store information from business or visiting cards using Optical Character Recognition (OCR) technology.  
It helps users digitize contact details — such as name, company, phone, and email — automatically and maintain a list of saved business cards locally on the device.

---

## 🚀 Core Functionalities

### 1. Image Capture
- Capture a card using the **camera** or select an existing image from the **gallery**.  
- The selected image is displayed in the app before processing.

### 2. OCR Processing
- Extracts text from the captured image using **Google ML Kit’s Text Recognition API**.
- The app automatically:
  - Corrects image rotation (via EXIF data)
  - Crops to the region containing text
  - Filters out blurry or dark images before processing

### 3. Smart Text Parsing
Extracted OCR text is analyzed to detect key fields like:
- Name  
- Company  
- Email  
- Phone Number  
- Address  

Uses regex patterns and heuristic logic to identify structured data from unstructured OCR output.

### 4. Result Review Screen
Displays extracted fields in a clean, card-style layout with:
- Business card image preview  
- Editable name field (via dialog)  
- Expandable “Raw OCR Text” section  

### 5. Save & Edit
Users can:
- **Save** extracted details locally  
- **Edit & Save** to correct name or other details  

✅ On successful save, a green snackbar appears:  
> “Saved successfully”

### 6. Saved Cards Management
View all saved cards using the **📋 List** button.  
Cards appear in a bottom sheet with:
- Image thumbnail  
- Name, email, and phone number  
- Delete icon 🗑️  

Tapping a card opens it in the Result View.

### 7. Local Storage
Cards are persisted locally using **SharedPreferences** in JSON format, including:
- Extracted fields  
- Raw OCR text  
- Image path  
- Unique ID (UUID)  

---

## 🧰 Technologies Used

| Category | Technology / Library | Purpose |
|-----------|----------------------|----------|
| Framework | Flutter (Dart) | Cross-platform UI framework |
| State Management & Routing | GetX (get package) | Reactive state, navigation, and snackbars |
| OCR Engine | Google ML Kit (google_mlkit_text_recognition) | Text extraction from images |
| Image Processing | image package | Cropping, rotation correction, and brightness check |
| Storage | shared_preferences | Persistent local storage |
| Unique ID | uuid package | Generating card identifiers |
| UI / Design | Material 3 with custom theming | Modern, consistent user interface |

---

## 🗂️ App Architecture

```

lib/
├── controllers/
│   └── card_controllers.dart      # Manages image capture, OCR, parsing, saving
├── models/
│   └── business_card.dart         # Data model for saved cards
├── routes/
│   └── app_pages.dart             # Defines app navigation
├── services/
│   ├── image_service.dart         # Handles cropping, brightness & validation
│   └── ocr_service.dart           # Runs ML Kit text recognition
├── utils/
│   └── text_parser.dart           # Parses structured data from OCR text
├── views/
│   ├── home_view.dart             # Main landing page with scanner & saved cards
│   └── result_view.dart           # Shows extracted OCR results and save options
└── main.dart                      # Entry point, theming, and route setup

````

---

## 🧩 How It Works — Flow Summary
1. **User Action:** Pick or capture an image  
2. **ImageService:** Validates image quality & crops region of interest  
3. **OcrService:** Extracts text via Google ML Kit  
4. **TextParser:** Identifies name, email, phone, company, and address  
5. **ResultView:** Displays extracted structured data  
6. **User Saves:** Data stored locally via SharedPreferences  
7. **HomeView:** Displays saved cards  

---

## 💾 Data Structure Example
```json
{
  "id": "c72b52e4-91a0-4d7e-80b5-9f4d9f9a1cde",
  "name": "John Doe",
  "company": "Tech Solutions Ltd",
  "email": "john.doe@techsolutions.com",
  "phone": "+15551234567",
  "address": "123 Business Road, Chennai, India",
  "rawText": "John Doe\nTech Solutions Ltd\nEmail: john.doe@techsolutions.com\nPhone: +15551234567\n123 Business Road, Chennai, India",
  "imagePath": "/storage/emulated/0/Android/data/.../card.jpg"
}
````

---

## 🧪 Testing & Validation

✅ **Tested Scenarios:**

* Gallery and camera input
* OCR accuracy across various fonts and layouts
* Parsing of emails, phones, and company names
* Local saving and deletion
* GetX state reactivity and navigation

---

## ⚠️ Limitations / Known Issues

| Issue                     | Description / Cause         | Possible Improvement                           |
| ------------------------- | --------------------------- | ---------------------------------------------- |
| OCR accuracy varies       | Blurry or poorly lit images | Add preprocessing filters or lighting guidance |
| Address parsing imperfect | Heuristic-based logic       | Use NLP-based entity extraction                |
| No cloud sync             | Local-only storage          | Add Firebase or Supabase integration           |
| Duplicate entries         | Same card saved twice       | Detect duplicates by email or hash             |

---

## 🧱 Future Enhancements

* 🔍 Search functionality in saved cards
* ☁️ Cloud backup with Firebase or Supabase
* 🧾 Export contacts (vCard / CSV)
* 📱 Enhanced ML-based name detection
* 🌐 Multi-language OCR support

---

## 📸 App Screenshots

📸 App Screenshots are available at the assets/screenshots/ folder. You can find the app's actual screenshots inside this directory.

---

## 📦 APK Release

The **release APK** is available in the following location:
📁 **`assets/APK/`** folder inside the project directory.

### To Install:

1. Open the `assets/APK/` folder in the project directory.
2. Copy the `.apk` file to your Android device (or download via file manager).
3. On the Android device, tap the APK file to install (enable “Install unknown apps” / “Install from unknown sources” if prompted).

---

## 🛠️ Installation (For Developers)

### Prerequisites

* Flutter SDK (latest stable)
* Android Studio or VS Code
* Android SDK + Platform Tools

### Steps

```bash
# 1. Clone this repository
git clone https://github.com/your-username/visi_scan.git
cd visi_scan

# 2. Get all dependencies
flutter pub get

# 3. Run in debug mode
flutter run

# 4. Build release APK (optional)
flutter build apk --release
```

---

## 📖 Conclusion

The Visiting Card Scanner app is a complete end-to-end mobile solution for digitizing business cards.
Built with Flutter + GetX, it integrates Google ML Kit OCR, smart text parsing, and local data persistence to deliver a fast and intuitive offline experience.



