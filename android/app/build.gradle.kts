import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: values come from android/key.properties (NOT committed).
// See ANDROID_RELEASE_GUIDE.md. Without that file, release builds fall back to
// the debug key so local testing still works — such builds must NOT be uploaded.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
// The App Bundle is the Google Play upload artifact: never let it be built
// with the debug key by accident. (A debug-signed APK is still allowed for
// local testing.)
if (!hasReleaseKey && gradle.startParameter.taskNames.any { it.contains("bundleRelease", ignoreCase = true) }) {
    throw GradleException(
        "Release App Bundle requires android/key.properties (see ANDROID_RELEASE_GUIDE.md). " +
            "Refusing to produce a debug-signed bundle.",
    )
}

android {
    // Final Google Play ID. Never change it after the first upload.
    namespace = "com.hage.janaazo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent store ID (Google Play package name).
        applicationId = "com.hage.janaazo"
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
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("WARNING: android/key.properties not found - release build is signed with the DEBUG key. Do not upload it to Google Play.")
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

flutter {
    source = "../.."
}

// Every release bundle also gets a numbered copy in <project>/releases/, e.g.
// hage-janaazo-1.0.1-2.aab (version name - version code), so a new build never
// replaces an earlier one. build/.../app-release.aab is still written as usual.
val copyNumberedReleaseBundle by tasks.registering(Copy::class) {
    val versionName = flutter.versionName
    val versionCode = flutter.versionCode
    from(layout.buildDirectory.file("outputs/bundle/release/app-release.aab"))
    into(rootProject.file("../releases"))
    rename { "hage-janaazo-$versionName-$versionCode.aab" }
}
tasks.matching { it.name == "bundleRelease" }.configureEach {
    finalizedBy(copyNumberedReleaseBundle)
}
