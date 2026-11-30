import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.firebase.crashlytics")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Written by android.yml from GitHub secrets, or kept locally. Never commit it.
val devSigningProperties = Properties()
val devSigningPropertiesFile = rootProject.file("dev-signing.properties")
if (devSigningPropertiesFile.exists()) {
    devSigningProperties.load(FileInputStream(devSigningPropertiesFile))
}

android {
    namespace = "org.arisehub.save_it"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        // Prefix is the example in docs/01-architecture.md until T01.2 agrees it.
        applicationId = "org.arisehub.saveit"
        minSdk = 28
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationId = "org.arisehub.saveit.dev"
            resValue("string", "app_name", "Save It Dev")
        }
        create("prod") {
            dimension = "env"
            applicationId = "org.arisehub.saveit"
            resValue("string", "app_name", "Save It")
        }
    }

    signingConfigs {
        if (devSigningPropertiesFile.exists()) {
            create("devShared") {
                storeFile = rootProject.file(devSigningProperties.getProperty("storeFile"))
                storePassword = devSigningProperties.getProperty("storePassword")
                keyAlias = devSigningProperties.getProperty("keyAlias")
                keyPassword = devSigningProperties.getProperty("keyPassword")
            }
        }
        if (keystorePropertiesFile.exists()) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

androidComponents {
    onVariants { variant ->
        if (variant.flavorName == "dev" && devSigningPropertiesFile.exists()) {
            variant.signingConfig.setConfig(android.signingConfigs.getByName("devShared"))
        }
    }
}

flutter {
    source = "../.."
}

// Prod has no google-services.json yet. The dev file lives in src/dev.
tasks.matching { task ->
    task.name.contains("GoogleServices") && task.name.contains("Prod")
}.configureEach {
    enabled = false
}
