import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeyProperties = Properties().apply {
    val propertiesFile = rootProject.file("key.properties")
    if (propertiesFile.exists()) {
        propertiesFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "com.example.glacier"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.glacier"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // 拆分架构打包时 versionCode 会带架构偏移，这里保留 pubspec 里的原始构建号供更新检查使用。
        resValue("string", "glacier_build_number", flutter.versionCode.toString())
    }

    buildFeatures {
        resValues = true
    }

    // AGP 9 lint crashes inside video_player_android under the JDK that Flutter
    // uses; skip the release-only "vital" lint pass. The APK output is unaffected.
    lint {
        checkReleaseBuilds = false
    }

    buildTypes {
        release {
            val storePath = releaseKeyProperties.getProperty("storeFile")
            val hasReleaseKey = !storePath.isNullOrBlank()
            if (hasReleaseKey) {
                signingConfigs.create("release") {
                    storeFile = rootProject.file(storePath!!)
                    storePassword = releaseKeyProperties.getProperty("storePassword")
                    keyAlias = releaseKeyProperties.getProperty("keyAlias")
                    keyPassword = releaseKeyProperties.getProperty("keyPassword")
                }
                signingConfig = signingConfigs.getByName("release")
            } else {
                signingConfig = signingConfigs.getByName("debug")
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
