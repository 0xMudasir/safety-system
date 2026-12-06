plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.fyp.safetysystem"
    // permission_handler compiles against API 37 (D-029); targetSdk stays 36.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs the newer Java APIs on older Android (D-030).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // DECISIONS B-8 (D-022).
        applicationId = "com.fyp.safetysystem"
        // Android 10 (API 29) to Android 16 (API 36): OE-1, CMP-1.
        minSdk = 29
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO(D4): sign release builds with the team's upload key.
            // TODO(D4): add the R8 rules flutter_local_notifications documents (GSON).
            signingConfig = signingConfigs.getByName("debug")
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
    // The version flutter_local_notifications 23.0.4 documents (D-030).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
