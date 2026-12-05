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
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

// Flutter's `--no-pub` skips generation of this file. The Flutter Gradle
// plugin otherwise treats an absent file as an empty plugin list and can
// produce an APK whose platform channels fail only at runtime.
val flutterPluginMetadataFile = file("../.flutter-plugins-dependencies")
check(flutterPluginMetadataFile.isFile) {
    "Flutter plugin metadata is missing. Run `flutter pub get --offline --enforce-lockfile` before building Android."
}
val flutterPluginMetadata = groovy.json.JsonSlurper()
    .parseText(flutterPluginMetadataFile.readText()) as? Map<*, *>
val androidPluginNames = (((flutterPluginMetadata?.get("plugins") as? Map<*, *>)
    ?.get("android") as? List<*>) ?: emptyList<Any>())
    .mapNotNull { (it as? Map<*, *>)?.get("name") as? String }
    .toSet()
val requiredAndroidPlugins = setOf("flutter_secure_storage", "url_launcher_android")
val missingAndroidPlugins = requiredAndroidPlugins - androidPluginNames
check(missingAndroidPlugins.isEmpty()) {
    "Flutter Android plugin metadata is incomplete: ${missingAndroidPlugins.sorted().joinToString()}. Run `flutter pub get --offline --enforce-lockfile` before building Android."
}
val generatedPluginRegistrantFile = file(
    "app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java",
)
check(generatedPluginRegistrantFile.isFile) {
    "Flutter Android plugin registrant is missing. Run `flutter pub get --offline --enforce-lockfile` before building Android."
}
val generatedPluginRegistrant = generatedPluginRegistrantFile.readText()
val requiredRegistrations = setOf(
    "com.it_nomads.fluttersecurestorage.FlutterSecureStoragePlugin",
    "io.flutter.plugins.urllauncher.UrlLauncherPlugin",
    "com.mr.flutter.plugin.filepicker.FilePickerPlugin",
)
val missingRegistrations = requiredRegistrations.filterNot(generatedPluginRegistrant::contains)
check(missingRegistrations.isEmpty()) {
    "Flutter Android plugin registrant is incomplete: ${missingRegistrations.sorted().joinToString()}. Run `flutter pub get --offline --enforce-lockfile` before building Android."
}

include(":app")
