import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// release 签名（2026-11-13 定档：唯一签名——旧 debug 签名链条彻底废弃，
// 云端与手机端同一套 abscondix-release.jks；key.properties 必须存在，
// 缺失=构建失败（不再回落 debug）。密钥文件与口令永不入库。
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (!keystorePropertiesFile.exists()) {
    throw GradleException(
        "[signing] key.properties 缺失——唯一签名制（2026-11-13 废 debug 链），" +
        "必须配置 abscondix-release.jks；指引见 docs/ops/DEVELOPMENT.md"
    )
}
keystoreProperties.load(FileInputStream(keystorePropertiesFile))

android {
    namespace = "com.abscondix.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications（2026-09-07 系统通知）要求 core library desugaring
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.abscondix.app"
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
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            // 2026-11-13 唯一签名制：一律 release（debug 回落分支已废弃）
            signingConfig = signingConfigs.getByName("release")
            // R8 收敛规则（2026-09-10 OCR）：ML Kit 未随包 script 模型类的 dontwarn
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            // 验收批 2026-10-18（真机截图机制前置）：debug 构建统一用 release
            // keystore——否则 debug(~/.android/debug.keystore) 覆盖 release 后
            // 再装 release 报 INSTALL_FAILED_UPDATE_INCOMPATIBLE 实锚（双签名
            // 互装死锁）。此后 flutter drive 的 debug 包与正式包可互覆盖。
            signingConfig = if (keystorePropertiesFile.exists())
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // 端上 OCR（2026-09-10 转文字）：ML Kit 中文文字识别模型 v2（bundled 离线，免费）。
    // 插件 0.17.1 对 script 模型仅 compileOnly（拉丁模型才 implementation）——
    // 用 ChineseScript 必须在 app 侧显式引入，版本跟随插件 android/build.gradle 16.0.1。
    implementation("com.google.mlkit:text-recognition-chinese:16.0.1")
}
