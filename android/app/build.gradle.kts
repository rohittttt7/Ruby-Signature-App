import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseSigningFile = rootProject.file("key.properties")
val releaseSigningProperties = Properties().apply {
    if (releaseSigningFile.isFile) {
        releaseSigningFile.inputStream().use { load(it) }
    }
}
val releaseSigningPassword = providers.environmentVariable("RUBYS_SIGNATURE_KEYSTORE_PASSWORD").orNull
val releaseStorePassword = releaseSigningProperties.getProperty("storePassword") ?: releaseSigningPassword
val releaseKeyPassword = releaseSigningProperties.getProperty("keyPassword") ?: releaseSigningPassword
val missingReleaseSigningProperties = mapOf(
    "storeFile" to releaseSigningProperties.getProperty("storeFile"),
    "keyAlias" to releaseSigningProperties.getProperty("keyAlias"),
    "storePassword" to releaseStorePassword,
    "keyPassword" to releaseKeyPassword,
).filterValues { it.isNullOrBlank() }.keys

android {
    namespace = "com.rubyssignature.ruby_signature"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.rubyssignature.app"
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
            storeFile = releaseSigningProperties.getProperty("storeFile")?.let { rootProject.file(it) }
            storeType = releaseSigningProperties.getProperty("storeType")
            storePassword = releaseStorePassword
            keyAlias = releaseSigningProperties.getProperty("keyAlias")
            keyPassword = releaseKeyPassword
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    doFirst {
        check(missingReleaseSigningProperties.isEmpty()) {
            "Missing release signing settings: " + missingReleaseSigningProperties.joinToString() +
                ". Use android/key.properties for the keystore settings and " +
                "RUBYS_SIGNATURE_KEYSTORE_PASSWORD for the build password."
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
