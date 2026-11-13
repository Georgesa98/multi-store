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

    // tink-android 1.23.0 (pulled in by flutter_secure_storage) pins
    // androidx.annotation:annotation-jvm to 1.8.2 in its POM, and 1.8.2 was
    // never published (the line goes 1.8.1 -> 1.9.0), so Gradle fails to
    // resolve the plugin's compile classpath. Annotation is source- and
    // binary-compatible across those versions, so pin the newest published one.
    // Applied to every subproject because plugin modules resolve on their own
    // classpaths, not through the app.
    configurations.configureEach {
        resolutionStrategy.force("androidx.annotation:annotation-jvm:1.9.1")
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
