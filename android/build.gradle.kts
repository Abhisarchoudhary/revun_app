// android/build.gradle.kts

buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }

    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    afterEvaluate {
        extensions.findByName("android")?.let { ext ->
            (ext as com.android.build.gradle.BaseExtension).apply {
                // Some plugins (e.g. awesome_notifications) still call the
                // deprecated `compileSdkVersion 34`, which on AGP 8.9+ fails to
                // populate the compileSdk provider — the Java compile task then
                // throws "Cannot query the value of this provider...". Forcing it
                // to the app's level repopulates the provider.
                compileSdkVersion(36)
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
            }
        }
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")

    // Force a consistent JVM target (17) across every subproject (plugins included).
    // Some plugins (e.g. flutter_facebook_auth) default Java to 1.8 while Kotlin
    // compiles to 21 on a JDK 21 toolchain, which fails JVM-target validation.
    val configureJvmTarget: Project.() -> Unit = {
        extensions.findByType(com.android.build.gradle.BaseExtension::class.java)?.apply {
            compileOptions {
                sourceCompatibility = JavaVersion.VERSION_17
                targetCompatibility = JavaVersion.VERSION_17
            }
        }
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
                // Target 17 makes Kotlin emit invokedynamic string concat
                // (java.lang.invoke.StringConcatFactory), which a module's own R8
                // (e.g. twilio_voice) flags as a missing class. Inline concat avoids it.
                freeCompilerArgs.add("-Xstring-concat=inline")
            }
        }
    }
    // :app already sets JVM 17 in its own build.gradle.kts and is force-evaluated
    // above (so it's already finalized). Only fix the remaining plugin subprojects.
    if (project.name != "app") {
        afterEvaluate { configureJvmTarget() }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
