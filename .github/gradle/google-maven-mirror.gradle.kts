val mirror = "https://maven-central.storage-download.googleapis.com/maven2/"

fun RepositoryHandler.useMirrorForPlugins() {
    // Si la lista está vacía, Gradle usaría sus defaults implícitos.
    // Al añadir algo, debemos restaurarlos explícitamente.
    if (isEmpty()) {
        gradlePluginPortal()
        mavenCentral()
        google()
    }
    // Reemplaza solo Maven Central por el espejo, sin tocar el Plugin Portal.
    val central = filterIsInstance<MavenArtifactRepository>().filter {
        it.url.host == "repo.maven.apache.org" || it.url.host == "repo1.maven.org"
    }
    if (none { it is MavenArtifactRepository && it.url.toString() == mirror }) {
        maven(mirror) { name = "GoogleMavenCentralMirror" }
    }
    removeAll(central.toSet())
}

fun RepositoryHandler.useMirrorForDependencies() {
    val central = filterIsInstance<MavenArtifactRepository>().filter {
        it.url.host == "repo.maven.apache.org" || it.url.host == "repo1.maven.org"
    }
    if (none { it is MavenArtifactRepository && it.url.toString() == mirror }) {
        maven(mirror) { name = "GoogleMavenCentralMirror" }
    }
    removeAll(central.toSet())
}

settingsEvaluated {
    pluginManagement.repositories.useMirrorForPlugins()
    dependencyResolutionManagement.repositories.useMirrorForDependencies()
}

allprojects {
    buildscript.repositories.useMirrorForDependencies()
    afterEvaluate { repositories.useMirrorForDependencies() }
}