plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.selfbot.starshipflightsimulator"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.selfbot.starshipflightsimulator"
        minSdk = 23
        targetSdk = 35
        versionCode = 2
        versionName = "0.1.0-beta"
    }

    buildTypes {
        debug {
            applicationIdSuffix = ""
            versionNameSuffix = "-debug"
        }
        release {
            isMinifyEnabled = false
            // Release signing is intentionally supplied by the release environment.
            // Never commit a signing keystore or passwords to this repository.
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}
