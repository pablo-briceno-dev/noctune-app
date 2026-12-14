// .github/gradle/google-maven-mirror.gradle.kts
val mirror = "https://maven-central.storage-download.googleapis.com/maven2/"

fun RepositoryHandler.useMirror() {
    val central = filterIsInstance<MavenArtifactRepository>().filter {
        it.url.host == "repo.maven.apache.org" || it.url.host == "repo1.maven.org"
    }
    if (none { it is MavenArtifactRepository && it.url.toString() == mirror }) {
        maven(mirror) { name = "GoogleMavenCentralMirror" }
    }
    removeAll(central.toSet())
}

settingsEvaluated {
    pluginManagement.repositories.useMirror()
    dependencyResolutionManagement.repositories.useMirror()
}

allprojects {
    buildscript.repositories.useMirror()
    afterEvaluate { repositories.useMirror() }
}