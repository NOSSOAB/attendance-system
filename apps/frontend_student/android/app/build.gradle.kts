
import java.util.Properties

val releasePropertiesFile = rootProject.file("key.properties")
val releaseProperties = Properties()
if (releasePropertiesFile.isFile) {
    releasePropertiesFile.inputStream().use(releaseProperties::load)
}

val releaseSigningReady = listOf(
    "storeFile", "storePassword", "keyAlias", "keyPassword",
).all { releaseProperties.getProperty(it)?.isNotBlank() == true }

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// Opt in only for local x64 emulator checks. Distributable APKs remain arm64.
val emulatorTestAbi = System.getenv("EMULATOR_TEST_ABI") == "true"

android {
    namespace = "com.example.frontend_student"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.smartattendance.mobile.v2"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        ndk {
            abiFilters.clear()
            abiFilters += if (emulatorTestAbi) "x86_64" else "arm64-v8a"
        }
    }

    buildFeatures {
        buildConfig = true
    }

    signingConfigs {
        if (releaseSigningReady) {
            create("release") {
                storeFile = file(releaseProperties.getProperty("storeFile"))
                storePassword = releaseProperties.getProperty("storePassword")
                keyAlias = releaseProperties.getProperty("keyAlias")
                keyPassword = releaseProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            if (releaseSigningReady) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

dependencies {
    implementation("com.google.mediapipe:tasks-vision:0.10.14")
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.20.0")
}

gradle.taskGraph.whenReady {
    val requestsReleaseArtifact = allTasks.any {
        it.project == project &&
            (it.name.startsWith("assemble") ||
                it.name.startsWith("bundle") ||
                it.name.startsWith("package")) &&
            it.name.contains("Release")
    }

    if (requestsReleaseArtifact && !releaseSigningReady) {
        throw GradleException(
            "Release signing is required. Create android/key.properties from android/key.properties.example.",
        )
    }
}

flutter {
    source = "../.."
}
