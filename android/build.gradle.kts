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
subprojects {
    project.evaluationDependsOn(":app")
    if (project.name != "app" && JavaVersion.current() < JavaVersion.VERSION_21) {
        // AGP 9.3.1 Lint (JavaDocParser) calls Java 21's List.removeLast().
        // Keep full lint on :app, and avoid crashing external pub-cache plugins when building locally on JDK 17.
        tasks.matching { it.name == "lintVitalAnalyzeRelease" || it.name == "lintVitalReportRelease" }.configureEach {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
