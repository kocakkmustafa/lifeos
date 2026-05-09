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

# Google Play Core (deferred components)
-keep class com.google.android.play.core.** { *; }

# Health Connect
-keep class androidx.health.** { *; }
