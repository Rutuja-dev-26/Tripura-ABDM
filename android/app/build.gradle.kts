import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load key.properties from the current module folder (android/app/key.properties)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    //namespace = "com.plus91.medixcelabdm.medixcel_abdm"  //UAT
    namespace = "com.plus91.medixcelabdm.medixcel_abdm"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        //applicationId = "com.plus91.medixcelabdm.medixcel_abdm" ////UAT
        applicationId = "com.plus91.medixcelabdm.medixcel_abdm"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = 1
        versionName = "1.0.0"
        /*versionCode = 33
        versionName = "1.0.33"*/
    }

    signingConfigs {
        // create a release signing config using values from key.properties (if present)
        create("release") {
            // safe cast to String? - will be null if not present
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        // configure release build to use signingConfig created above
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            // other release options:
            isMinifyEnabled = false
            isShrinkResources = false
        }
        // keep debug as is (or override if required)
    }
}

flutter {
    source = "../.."
}
