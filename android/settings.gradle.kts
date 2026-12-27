try {
    System.clearProperty("ANDROID_PREFS_ROOT")
    val peClass = Class.forName("java.lang.ProcessEnvironment")
    
    val fieldsToClean = listOf("theEnvironment", "theCaseInsensitiveEnvironment", "theUnmodifiableEnvironment")
    for (fieldName in fieldsToClean) {
        try {
            val f = peClass.getDeclaredField(fieldName)
            f.isAccessible = true
            val map = f.get(null) as? MutableMap<Any, Any>
            map?.keys?.removeIf { it.toString().equals("ANDROID_PREFS_ROOT", ignoreCase = true) }
        } catch (_: Throwable) {}
    }
} catch (_: Throwable) {}

pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.9.1" apply false
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")
