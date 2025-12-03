// Top-level build file where you can add configuration options common to all sub-projects/modules.
// Ini adalah baris yang hilang dan WAJIB untuk Firebase:
// android/build.gradle.kts

buildscript {
    
    // Deklarasikan versi Kotlin sebagai variabel lokal Gradle 
    dependencies {
        val kotlin_version by extra("1.8.20") // Menggunakan delegasi 'by extra'
        
        // PLUGIN ANDROID TOOLS (Menggunakan sintaks Kotlin DSL: '()' dan double quotes)
        classpath("com.android.tools.build:gradle:8.0.0") 

        // PLUGIN KOTLIN
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version")

        // PLUGIN GOOGLE SERVICES (WAJIB UNTUK FIREBASE)
        classpath("com.google.gms:google-services:4.4.0") 
    }
    
    // Repositories tetap di sini
    repositories {
        google()
        mavenCentral()
    }
}
// ----------------------------------------------------------------------

// ... Lanjutkan dengan kode allprojects dan tasks yang sudah ada ...

// ----------------------------------------------------------------------

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// --- Kode Konfigurasi Direktori Build Anda ---

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}