// Top of android/app/build.gradle.kts
import java.util.Properties
import java.io.FileInputStream
import java.io.File // Make sure this import is present
import kotlin.io.path.exists

val keyProperties = Properties()
// Use project.projectDir.parentFile to correctly locate key.properties in the 'android' directory
val keyPropertiesFile = project.projectDir.parentFile.resolve("key.properties")

if (keyPropertiesFile.exists()) {
    keyProperties.load(FileInputStream(keyPropertiesFile))
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.wingsandwallets.habitforge"
    // home_widget's glance-appwidget needs compileSdk 37+ (targetSdk is unchanged)
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    // Required by flutter_local_notifications, home_widget, share_plus and other plugins
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // Flag to enable support for the new language APIs
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.wingsandwallets.habitforge"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    
    dependencies {
        implementation(kotlin("stdlib-jdk8"))
        // Required for Java 8 language features support
        coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    }

    signingConfigs {
        create("release") {
            if (keyPropertiesFile.exists()) {
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
            } else {
                println("Release signing key not found. Using debug signing for release build type.")
                // Inherit from the debug signing configuration
                initWith(signingConfigs.getByName("debug"))
            }
        }
    }

    buildTypes {
        release {
            // Enables code shrinking, obfuscation, and optimization for release builds.
            isMinifyEnabled = true  // In Kotlin DSL, boolean properties often use "is" prefix
            isShrinkResources = true // In Kotlin DSL
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            signingConfig = signingConfigs.getByName("release") // This line is crucial
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
    }
}

flutter {
    source = "../.."
}
