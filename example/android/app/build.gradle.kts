plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle 插件需要放在 Android 和 Kotlin 插件之后。
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ad.signals.ad_signals_core_example"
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
        // 示例应用包名，接入真实应用时请改成业务自己的 applicationId。
        applicationId = "com.ad.signals.ad_signals_core_example"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // 示例工程使用 debug 签名，真实发布时请替换为正式签名。
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
