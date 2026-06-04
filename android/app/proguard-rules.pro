# Flutter rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Drift / SQLite rules
-keep class net.sqlcipher.** { *; }
-keep class net.sqlcipher.database.** { *; }
-keep class org.sqlite.** { *; }

# Keep Drift classes
-keep class * extends com.google.crypto.tink.shaded.protobuf.GeneratedMessageLite { *; }
-keep class * implements com.google.crypto.tink.shaded.protobuf.MessageLite { *; }

# Prevent obfuscation of Drift generated classes if they are in a specific package
# -keep class com.example.lifeos.data.** { *; }

# Drift
-keep class drift.** { *; }
-keep class * extends drift.** { *; }

# Hive
-keep class hive.** { *; }
-keep class ** implements hive.TypeAdapter { *; }

# Supabase / GoTrue
-keep class io.supabase.** { *; }
-keep class io.ktor.** { *; }

# Freezed / JsonSerializable
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
    @kotlinx.serialization.Serializable <fields>;
}
-keep class **$Companion { *; }

# SQLCipher (additional androidx.sqlite coverage)
-keep class androidx.sqlite.** { *; }

# Google Play Core (deferred components) — referenced by Flutter engine but
# not added as a dependency since the app does not use deferred components.
# `-dontwarn` keeps R8 from failing on the missing class references.
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Health Connect
-keep class androidx.health.** { *; }

# Sentry — keep symbol names so stack traces map to the original code,
# and skip warnings for the Sentry SDK's optional reflective surfaces.
-keep class io.sentry.** { *; }
-dontwarn io.sentry.**

# In-App Purchase plugin — both StoreKit (iOS, no impact) and Play Billing
# (Android) generate Pigeon-bridge classes that reflection looks up by name.
-keep class io.flutter.plugins.inapppurchase.** { *; }
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**

# flutter_gemma → MediaPipe (on-device Gemma inference). R8 full-mode flags
# compile-time/optional classes (auto-value @Memoized, j2objc annotations,
# MediaPipe profiling protos) that aren't needed at runtime. These are the
# exact rules R8 emits in missing_rules.txt, plus a keep for the runtime
# MediaPipe classes the Gemma engine loads via JNI/reflection.
-dontwarn com.google.auto.value.**
-dontwarn com.google.j2objc.annotations.**
-dontwarn com.google.mediapipe.proto.**
-keep class com.google.mediapipe.** { *; }
