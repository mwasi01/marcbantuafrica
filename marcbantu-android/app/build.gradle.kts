plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

val releaseDjiApiKey = providers.gradleProperty("DJI_API_KEY")
    .orElse(providers.environmentVariable("DJI_API_KEY"))
    .orElse("")
    .get()
val debugDjiApiKey = providers.gradleProperty("DJI_DEBUG_API_KEY")
    .orElse(providers.environmentVariable("DJI_DEBUG_API_KEY"))
    .orElse("")
    .get()

fun buildConfigString(value: String): String =
    "\"${value.replace("\\", "\\\\").replace("\"", "\\\"")}\""

android {
    namespace = "com.marcbantu.africa"
    compileSdk {
        version = release(37)
    }

    defaultConfig {
        applicationId = "com.marcbantu.africa"
        minSdk = 24
        targetSdk = 37
        versionCode = 3
        versionName = "1.2.0"

        // Production API (Cloudflare Worker). Override per build type if needed.
        buildConfigField("String", "API_BASE", "\"https://api.marcbantuafrica.com\"")
        buildConfigField("String", "WEB_BASE", "\"https://marcbantuafrica.com\"")
        buildConfigField("String", "DJI_API_KEY", "\"\"")
        manifestPlaceholders["DJI_API_KEY"] = ""
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
            buildConfigField("String", "DJI_API_KEY", buildConfigString(debugDjiApiKey))
            manifestPlaceholders["DJI_API_KEY"] = debugDjiApiKey
        }
        release {
            optimization {
                enable = false
            }
            // Signed with the debug key so the release APK is installable out of the box.
            // Replace with your own keystore before publishing to Google Play.
            signingConfig = signingConfigs.getByName("debug")
            buildConfigField("String", "DJI_API_KEY", buildConfigString(releaseDjiApiKey))
            manifestPlaceholders["DJI_API_KEY"] = releaseDjiApiKey
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    buildFeatures {
        compose = true
        buildConfig = true
    }
}

dependencies {
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.lifecycle.runtime.ktx)
    implementation(libs.androidx.lifecycle.runtime.compose)
    implementation(libs.androidx.lifecycle.viewmodel.compose)
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.ui.graphics)
    implementation(libs.androidx.compose.ui.tooling.preview)
    implementation(libs.androidx.compose.material3)
    implementation(libs.androidx.compose.material.icons.extended)
    implementation(libs.coil.compose)
    implementation(libs.okhttp)
    implementation(libs.kotlinx.coroutines.android)
    implementation(libs.media3.exoplayer)
    implementation(libs.media3.exoplayer.hls)
    implementation(libs.media3.ui)
    implementation(libs.webrtc)
    implementation(libs.maplibre)
    implementation("com.dji:dji-sdk-v5-aircraft:5.20.1")
    compileOnly("com.dji:dji-sdk-v5-aircraft-provided:5.20.1")
    runtimeOnly("com.dji:dji-sdk-v5-networkImp:5.20.1")
    testImplementation("junit:junit:4.13.2")
    debugImplementation(libs.androidx.compose.ui.tooling)
}
