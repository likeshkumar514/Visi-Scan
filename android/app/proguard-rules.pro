# ===== ML Kit Text Recognition Fix =====
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.mlkit.vision.text.japanese.** { *; }
-keep class com.google.mlkit.vision.text.korean.** { *; }
-keep class com.google.mlkit.vision.text.devanagari.** { *; }

# Keep Firebase and annotation metadata
-keepattributes *Annotation*

# Avoid stripping Flutter plugin classes
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**
