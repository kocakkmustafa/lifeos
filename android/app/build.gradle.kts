@file:Suppress("DEPRECATION")

import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
// An unsigned compilation is an explicit smoke artifact, never a store build.
// This flag takes precedence even when a developer has local signing keys.
val unsignedPreparation = providers.environmentVariable("LIFEOS_UNSIGNED_PREPARATION").orNull == "1"
var signingPropertiesLoadFailed = false
if (!unsignedPreparation && keystorePropertiesFile.exists()) {
    try {
        keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
    } catch (_: Exception) {
        // Keep debug usable; the release task rejects this state below.
        signingPropertiesLoadFailed = true
    }
}
val verifyReleaseSigningIntent = tasks.register("verifyReleaseSigningIntent") {
    doLast {
        if (!unsignedPreparation) {
            val required = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
            if (signingPropertiesLoadFailed || !keystorePropertiesFile.isFile || required.any { keystoreProperties.getProperty(it).isNullOrBlank() }) {
                throw GradleException("Release signing is unavailable. Supply android/key.properties or explicitly set LIFEOS_UNSIGNED_PREPARATION=1 for a non-submittable smoke artifact.")
            }
            if (!file(keystoreProperties.getProperty("storeFile")).isFile) {
                throw GradleException("Release keystore file is unavailable; refusing to fall back to debug signing.")
            }
        }
    }
}
// Defer validation until a release build is requested, so normal debug builds
// still configure and run on fresh clones without access to signing material.
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(verifyReleaseSigningIntent)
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
    compileSdk = 37
    buildToolsVersion = "37.0.0"
    ndkVersion = "30.0.16248370"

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
                // FK6: ML Kit 16.0.1 (son sürüm) 32 bit OCR kütüphanesini
                // 4 KiB hizalı yayınlıyor; 64 bit kopyası 16 KiB. Yalnız
                // armeabi-v7a kopyası çıkarılır: o cihazlarda köprü yükleme
                // hatasını yakalar ve uygulama "fiş tarama kullanılamıyor" der.
                "lib/armeabi-v7a/libmlkit_google_ocr_pipeline.so",
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.takeIf { it.isNotBlank() }?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        applicationId = "com.mustafakaankocak.lifeos"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26 // Required by androidx.health.connect
        targetSdk = 37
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

            signingConfig = when {
                unsignedPreparation -> null
                keystorePropertiesFile.exists() -> signingConfigs.getByName("release")
                else -> null
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // FK6: fiş tarama. Paketli (bundled) ML Kit Latin metin tanıma: model
    // uygulamayla gelir, Play Hizmetleri'nden indirme ve ağ çağrısı yok.
    implementation("com.google.mlkit:text-recognition:16.0.1")
}
