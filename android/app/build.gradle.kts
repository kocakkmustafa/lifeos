import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

configurations.all {
    resolutionStrategy {
        force("androidx.activity:activity:1.9.3")
        force("androidx.activity:activity-ktx:1.9.3")
        force("androidx.fragment:fragment:1.8.5")
        force("androidx.fragment:fragment-ktx:1.8.5")
        force("androidx.core:core:1.13.1")
        force("androidx.core:core-ktx:1.13.1")
        force("androidx.browser:browser:1.8.0")
    }
}

android {
    namespace = "com.mustafakaankocak.lifeos"
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    // LifeOS 1.6 CPU/GPU release: flutter_gemma_litertlm's Native Assets hook
    // also stages optional Qualcomm Hexagon DSP skels. They are not used by
    // our runtime policy and the upstream QAIRT skels still have 4 KiB LOAD
    // alignment, so exclude them from every Android package.
    packaging {
        jniLibs {
            excludes += setOf(
                "**/libQnnHtpV73Skel.so",
                "**/libQnnHtpV75Skel.so",
                "**/libQnnHtpV79Skel.so",
                "**/libQnnHtpV81Skel.so",
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        applicationId = "com.mustafakaankocak.lifeos"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26 // Required by androidx.health.connect
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            isDebuggable = false
            isJniDebuggable = false

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )

            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                // key.properties absent (CI debug/smoke builds, fresh clones): fall back to
                // debug signing so non-release builds configure cleanly instead of throwing at
                // configuration time (which broke even `flutter build apk --debug`). Real store
                // releases supply key.properties and use the release config above; a debug-signed
                // release would be rejected by the stores anyway, so this fallback is safe.
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
