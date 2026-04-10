# =============================================================================
# LifeOS ProGuard Rules
# =============================================================================

# --- Flutter Engine ---
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keep class io.flutter.plugins.** { *; }

# --- Flutter Embedding ---
-keep class io.flutter.embedding.** { *; }

# --- Dart / Dart FFI ---
-keep class com.sun.jna.** { *; }
-dontwarn com.sun.jna.**

# --- Flutter Gemma / MediaPipe ---
-keep class com.google.mediapipe.** { *; }
-dontwarn com.google.mediapipe.**
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**

# --- Drift / SQLite (sqlite3_flutter_libs) ---
-keep class eu.simonbinder.** { *; }
-dontwarn eu.simonbinder.**
-keep class sqlite3.** { *; }
-dontwarn sqlite3.**

# --- Geolocator ---
-keep class com.baseflow.geolocator.** { *; }
-dontwarn com.baseflow.geolocator.**

# --- Flutter Local Notifications ---
-keep class com.dexterous.** { *; }
-dontwarn com.dexterous.**

# --- Background Downloader ---
-keep class com.bbflight.background_downloader.** { *; }
-dontwarn com.bbflight.background_downloader.**

# --- Package Info Plus ---
-keep class dev.fluttercommunity.plus.packageinfo.** { *; }

# --- Flutter Secure Storage ---
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-dontwarn com.it_nomads.fluttersecurestorage.**

# --- General: keep annotations ---
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keepattributes Signature
-keepattributes Exceptions

# --- Prevent stripping of native methods ---
-keepclasseswithmembernames class * {
    native <methods>;
}

# --- Kotlin ---
-dontwarn kotlin.**
-keep class kotlin.Metadata { *; }
