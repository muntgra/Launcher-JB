// App de Android de Launcher JB (la pantalla de inicio de las apps JB). Solo celular.
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// FIRMA FIJA: Android solo deja instalar una versión nueva ENCIMA de la anterior (sin desinstalar y
// sin perder los ajustes) si las dos están firmadas con la misma clave. Es una clave de depuración
// estándar (contraseña pública «android») guardada en el repositorio (android/app/firma-launcherjb.jks
// + android/firma.properties) por decisión del dueño. NO cambiarla ni borrarla.
val firma = Properties().apply {
    val f = rootProject.file("firma.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val hayFirmaFija = firma.getProperty("storeFile") != null

android {
    namespace = "com.boccanera.launcherjb"
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.boccanera.launcherjb"
        minSdk = maxOf(flutter.minSdkVersion, 26)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hayFirmaFija) {
            create("fija") {
                storeFile = file(firma.getProperty("storeFile"))
                storePassword = firma.getProperty("storePassword")
                keyAlias = firma.getProperty("keyAlias")
                keyPassword = firma.getProperty("keyPassword")
            }
        }
    }

    packaging {
        jniLibs {
            excludes += setOf("lib/x86_64/**", "lib/x86/**")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hayFirmaFija) "fija" else "debug")
            isMinifyEnabled = false
            isShrinkResources = false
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
