# Flutter / Firebase proguard rules — NEXORA GAMING
# Keep Flutter engine and plugin reflection targets.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep model classes used in Firestore serialization
-keep class com.nexora.gaming.** { *; }

# image_picker / file_picker / gal
-keep class io.flutter.plugins.imagepicker.** { *; }
-keep class com.mr.flf.** { *; }
