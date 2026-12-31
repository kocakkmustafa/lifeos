// `android { }` below is the old form: the build keeps `android.newDsl=false`.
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

// L2-199: a missing, unknown or wrong build setting stops the build before any
// task runs. The one list is tool/policy/build_settings.json. This call
// hands the values over in the environment, not in its arguments.
val buildSettingsTask = Regex("(?:compileFlutterBuild|pre)(Debug|Profile|Release)(?:Build)?")
gradle.taskGraph.whenReady {
    allTasks.filter { it.project == project }
        .mapNotNull { buildSettingsTask.matchEntire(it.name)?.groupValues?.get(1)?.lowercase() }
        .distinct()
        .forEach { mode ->
            val root = rootProject.projectDir.parentFile
            val check = ProcessBuilder(
                "python3", "-I", "tool/build_settings.py", "build",
                "--platform", "android", "--mode", mode,
            ).directory(root).redirectErrorStream(true)
            check.environment().apply {
                put("LIFEOS_DART_DEFINES", project.findProperty("dart-defines")?.toString().orEmpty())
                put("LIFEOS_FRONT_END_OPTIONS", project.findProperty("extra-front-end-options")?.toString().orEmpty())
                put("LIFEOS_TARGET", project.findProperty("target")?.toString().orEmpty())
                put("LIFEOS_UNSIGNED_PREPARATION", providers.environmentVariable("LIFEOS_UNSIGNED_PREPARATION").orNull.orEmpty())
            }
            val run = try {
                check.start()
            } catch (e: java.io.IOException) {
                throw GradleException("python3 is required to check the build settings.", e)
            }
            val output = run.inputStream.bufferedReader().readText()
            if (run.waitFor() != 0) throw GradleException(output.trim())
        }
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

    packaging {
        jniLibs {
            excludes += setOf(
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
    // L2-165: Google's data layer to the LifeOS Wear OS app, pinned. Used only
    // after Dart sent the owner tag (release switch kQuickIntents).
    implementation("com.google.android.gms:play-services-wearable:20.0.1")
    // Test only, never shipped: plain unit tests, as in the Wear OS module.
    testImplementation("junit:junit:4.13.2")
}
