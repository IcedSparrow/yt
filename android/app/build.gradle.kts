import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

/*
 * Release configuration lives in android/key.properties (never committed):
 *   storeFile=/absolute/path/upload-keystore.jks
 *   storePassword=...
 *   keyAlias=upload
 *   keyPassword=...
 *   admob.appId=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY
 * See android/key.properties.example and ADMOB_SETUP.md.
 */
val keyProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

// Google's official sample AdMob App ID – safe for development only.
val testAdmobAppId = "ca-app-pub-3940256099942544~3347511713"
val admobAppIdPattern = Regex("^ca-app-pub-\\d{16}~\\d{10}$")
val allowTestAds = project.hasProperty("allowTestAds")

fun releaseAdmobAppId(): String {
    val id = (keyProperties.getProperty("admob.appId") ?: System.getenv("ADMOB_ANDROID_APP_ID") ?: "").trim()
    if (id.isEmpty() || id == testAdmobAppId || !admobAppIdPattern.matches(id)) {
        if (allowTestAds) return testAdmobAppId
        throw GradleException(
            "Release build needs a production AdMob App ID: set admob.appId in android/key.properties " +
                "(or ADMOB_ANDROID_APP_ID). For a local test build pass -PallowTestAds.",
        )
    }
    return id
}

android {
    namespace = "com.mediaconvert.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.mediaconvert.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = testAdmobAppId
        // Flutter only ships armeabi-v7a, arm64-v8a and x86_64; drop FFmpegKit's
        // unused 32-bit x86 libraries. (--split-per-abi sets its own filters.)
        if (!project.hasProperty("split-per-abi")) {
            ndk {
                abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86_64")
            }
        }
    }

    signingConfigs {
        if (keyProperties.getProperty("storeFile") != null) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            manifestPlaceholders["admobAppId"] = testAdmobAppId
        }
        release {
            // Evaluated lazily only when a release task actually runs.
            manifestPlaceholders["admobAppId"] =
                if (gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }) {
                    releaseAdmobAppId()
                } else {
                    testAdmobAppId
                }
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    packaging {
        jniLibs {
            // Keep .so files uncompressed & page-aligned (16 KB page size support).
            useLegacyPackaging = false
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.17.0")
}

flutter {
    source = "../.."
}
