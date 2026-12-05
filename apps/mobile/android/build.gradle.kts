allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// maplibre_gl 0.28 declares Java 21; the toolchain here is JDK 17 (ADR-0008 map plugin).
// Its sources compile as Java 17, so pin that plugin's Java compile level.
subprojects {
    if (name == "maplibre_gl") {
        afterEvaluate {
            val android = extensions.getByName("android")
            val options = android.javaClass.getMethod("getCompileOptions").invoke(android)
            for (setter in listOf("setSourceCompatibility", "setTargetCompatibility")) {
                options.javaClass.getMethod(setter, JavaVersion::class.java).invoke(options, JavaVersion.VERSION_17)
            }
            tasks.withType<JavaCompile>().configureEach {
                sourceCompatibility = "17"
                targetCompatibility = "17"
            }
            tasks.matching { it.name.startsWith("compile") && it.name.endsWith("Kotlin") }.configureEach {
                val opts = javaClass.getMethod("getCompilerOptions").invoke(this)
                val jvm17 = Class.forName("org.jetbrains.kotlin.gradle.dsl.JvmTarget", true, opts.javaClass.classLoader)
                    .getField("JVM_17").get(null)
                @Suppress("UNCHECKED_CAST")
                (opts.javaClass.getMethod("getJvmTarget").invoke(opts) as Property<Any>).set(jvm17)
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
