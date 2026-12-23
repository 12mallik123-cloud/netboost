plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.netboost.free"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.netboost.free"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0-free"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}
