// L2-165 — the LifeOS Wear OS app: an own module beside the Flutter app.
// Built only on request (`-Plifeos.wear=1`, settings.gradle.kts), so the
// phone app's Flutter build is unchanged. Same application id as the phone
// app: Google's data layer joins the two only by id and signing key.
// One library: Google's data layer, pinned (licence in tool/policy).
plugins {
    id("com.android.application")
    id("kotlin-android")
}

android {
    namespace = "com.mustafakaankocak.lifeos.wear"
    compileSdk = 37
    buildToolsVersion = "37.0.0"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.mustafakaankocak.lifeos"
        minSdk = 30 // Wear OS 3
        targetSdk = 37
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            // Unsigned here: the signing step is in the release steps.
            signingConfig = null
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("com.google.android.gms:play-services-wearable:20.0.1")
    // Test only, never shipped: plain unit tests of the outbox.
    testImplementation("junit:junit:4.13.2")
}
