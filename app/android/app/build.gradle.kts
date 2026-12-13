import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing uses the existing upload key outside the repository.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        FileInputStream(keystorePropertiesFile).use { load(it) }
    }
}

fun verifyReleaseSigning() {
    check(keystorePropertiesFile.isFile) {
        "Release signing requires android/key.properties and the configured upload keystore."
    }
    val requiredKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    check(requiredKeys.all { !keystoreProperties.getProperty(it).isNullOrBlank() }) {
        "Complete all four release signing entries in android/key.properties."
    }
    val storePath = requireNotNull(keystoreProperties.getProperty("storeFile"))
    check(file(storePath).isFile) { "The configured release/upload keystore is unavailable." }
}

if (gradle.startParameter.taskNames.any { task ->
        task.substringAfterLast(':') in setOf("assembleRelease", "bundleRelease", "packageRelease")
    }) {
    verifyReleaseSigning()
}

android {
    namespace = "com.viewtracker.view_tracker"
    // flutter_local_notifications needs compileSdk 37 or newer.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications uses Java 8+ time APIs on older Android.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.viewtracker.view_tracker"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = keystoreProperties.getProperty("storeFile")?.takeIf { it.isNotBlank() }?.let { file(it) }
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

gradle.taskGraph.whenReady {
    if (allTasks.any { it.project == project && it.name == "preReleaseBuild" }) {
        verifyReleaseSigning()
    }
}
