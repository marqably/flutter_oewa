import java.util.zip.ZipFile
import org.gradle.api.DefaultTask
import org.gradle.api.file.DirectoryProperty
import org.gradle.api.file.RegularFileProperty
import org.gradle.api.provider.SetProperty
import org.gradle.api.tasks.Input
import org.gradle.api.tasks.InputFile
import org.gradle.api.tasks.OutputDirectory
import org.gradle.api.tasks.OutputFile
import org.gradle.api.tasks.PathSensitive
import org.gradle.api.tasks.PathSensitivity
import org.gradle.api.tasks.TaskAction

group = "com.marqably.flutter_oewa"
version = "1.0-SNAPSHOT"

buildscript {
    val kotlinVersion = "2.4.20"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.3.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.library")
}

// Unpack the vendored infonlinelib and iomb-library AARs locally within :flutter_oewa so host apps
// never need flatDir or extra repositories, and library AAR bundling (e.g. flutter build aar)
// packages both classes and raw config resources cleanly under Gradle 9 / AGP 9.
// Note: infonlinelib_2.5.0.aar contains classes.jar, res/raw/{oewa,szm}_infonline_lib_config,
// R.txt, and a minimal manifest (<uses-sdk minSdkVersion="19"/>, empty <application/>),
// with no proguard.txt, jni/, or assets/. ExtractAarClassesJarTask fails the build if a
// replacement AAR adds any of those, so nothing is silently dropped.
// iomb-library-1.1.2.aar (consent-free SDK) has no resources, but a proguard.txt, which is passed on
// below, and a <provider>, which is copied into src/main/AndroidManifest.xml.
abstract class ExtractAarClassesJarTask : DefaultTask() {
    @get:InputFile
    @get:PathSensitive(PathSensitivity.NONE)
    abstract val aarFile: RegularFileProperty

    /** AAR entries (or their path prefix) and manifest tags that this build passes on in another way. */
    @get:Input
    abstract val handledElsewhere: SetProperty<String>

    @get:OutputFile
    abstract val outputJar: RegularFileProperty

    @TaskAction
    fun extract() {
        val output = outputJar.get().asFile
        output.parentFile.mkdirs()
        ZipFile(aarFile.get().asFile).use { zip ->
            verifyNothingIsDropped(zip)
            val entry = requireNotNull(zip.getEntry("classes.jar")) {
                "classes.jar not found in ${aarFile.get().asFile}"
            }
            zip.getInputStream(entry).use { input ->
                output.outputStream().use { out -> input.copyTo(out) }
            }
        }
    }

    /**
     * This task only unpacks classes.jar. Fail loudly if a replacement AAR ships anything else
     * that a regular AAR dependency would have merged (resources, consumer rules, native libraries,
     * assets, nested jars, lint checks, or manifest entries) and that is not in [handledElsewhere],
     * so nothing is silently dropped.
     */
    private fun verifyNothingIsDropped(zip: ZipFile) {
        val aarName = aarFile.get().asFile.name
        val unsupportedEntries = zip.entries().asSequence()
            .filter { !it.isDirectory }
            .map { it.name }
            .filter { name ->
                name == "proguard.txt" ||
                    name == "lint.jar" ||
                    name.startsWith("res/") ||
                    name.startsWith("jni/") ||
                    name.startsWith("assets/") ||
                    name.startsWith("libs/")
            }
            .filterNot { name -> handledElsewhere.get().any(name::startsWith) }
            .toList()
        check(unsupportedEntries.isEmpty()) {
            "$aarName contains entries that :flutter_oewa does not unpack: $unsupportedEntries. " +
                "Update android/build.gradle.kts to handle them before upgrading the AAR."
        }

        val manifest = zip.getEntry("AndroidManifest.xml")?.let { entry ->
            zip.getInputStream(entry).use { it.readBytes().decodeToString() }
        }.orEmpty()
        val unsupportedManifestTags = listOf(
            "uses-permission",
            "permission",
            "uses-feature",
            "queries",
            "activity",
            "activity-alias",
            "service",
            "receiver",
            "provider",
            "meta-data",
        ).minus(handledElsewhere.get())
            .filter { tag -> Regex("<$tag[\\s/>]").containsMatchIn(manifest) }
        check(unsupportedManifestTags.isEmpty()) {
            "$aarName's AndroidManifest.xml declares $unsupportedManifestTags, which :flutter_oewa " +
                "does not merge. Copy them into android/src/main/AndroidManifest.xml before upgrading the AAR."
        }
    }
}

abstract class ExtractAarResTask : DefaultTask() {
    @get:InputFile
    @get:PathSensitive(PathSensitivity.NONE)
    abstract val aarFile: RegularFileProperty

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @TaskAction
    fun extract() {
        val targetDir = outputDir.get().asFile.canonicalFile
        targetDir.deleteRecursively()
        targetDir.mkdirs()
        ZipFile(aarFile.get().asFile).use { zip ->
            val entries = zip.entries()
            while (entries.hasMoreElements()) {
                val entry = entries.nextElement()
                if (!entry.isDirectory && entry.name.startsWith("res/")) {
                    val relativePath = entry.name.removePrefix("res/")
                    val outFile = targetDir.resolve(relativePath).canonicalFile
                    require(outFile.toPath().startsWith(targetDir.toPath())) {
                        "Invalid zip entry path: ${entry.name}"
                    }
                    outFile.parentFile.mkdirs()
                    zip.getInputStream(entry).use { input ->
                        outFile.outputStream().use { out -> input.copyTo(out) }
                    }
                }
            }
        }
    }
}

val infonlineLibAar = layout.projectDirectory.file("libs/infonlinelib_2.5.0.aar")

val extractInfonlineLibClassesJar = tasks.register<ExtractAarClassesJarTask>("extractInfonlineLibClassesJar") {
    aarFile.set(infonlineLibAar)
    handledElsewhere.set(setOf("res/"))
    outputJar.set(layout.buildDirectory.file("generated/infonlinelib/libs/infonlinelib_2.5.0.jar"))
}

val iombLibraryAar = layout.projectDirectory.file("libs/iomb-library-1.1.2.aar")

val extractIombLibraryClassesJar = tasks.register<ExtractAarClassesJarTask>("extractIombLibraryClassesJar") {
    aarFile.set(iombLibraryAar)
    handledElsewhere.set(setOf("proguard.txt", "provider"))
    outputJar.set(layout.buildDirectory.file("generated/iomb-library/libs/iomb-library-1.1.2.jar"))
}

val extractIombLibraryProguardRules = tasks.register<Copy>("extractIombLibraryProguardRules") {
    from(zipTree(iombLibraryAar)) { include("proguard.txt") }
    into(layout.buildDirectory.dir("generated/iomb-library/proguard"))
}

android {
    namespace = "com.marqably.flutter_oewa"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        minSdk = 24
    }

    buildFeatures {
        buildConfig = true
    }

    testOptions {
        unitTests {
            isIncludeAndroidResources = true
            isReturnDefaultValues = true
            all {
                it.useJUnitPlatform()

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

androidComponents {
    onVariants { variant ->
        val taskName = "extract${variant.name.replaceFirstChar { it.uppercaseChar() }}InfonlineLibRes"
        val extractResTask = tasks.register<ExtractAarResTask>(taskName) {
            aarFile.set(infonlineLibAar)
        }
        variant.sources.res?.addGeneratedSourceDirectory(
            extractResTask,
            ExtractAarResTask::outputDir,
        )
        variant.consumerProguardFiles.add(
            layout.file(extractIombLibraryProguardRules.map { it.destinationDir.resolve("proguard.txt") }),
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.localbroadcastmanager:localbroadcastmanager:1.1.0")
    implementation("androidx.preference:preference:1.2.1")
    implementation("com.google.android.gms:play-services-ads-identifier:18.3.0")
    implementation("com.google.android.gms:play-services-base:18.11.1")
    implementation(files(extractInfonlineLibClassesJar.flatMap { it.outputJar }))

    // The consent-free SDK and the dependencies listed in libs/iomb-library-1.1.2.pom.
    implementation(files(extractIombLibraryClassesJar.flatMap { it.outputJar }))
    implementation("androidx.lifecycle:lifecycle-extensions:2.2.0")
    implementation("androidx.preference:preference-ktx:1.2.1")
    implementation("com.google.dagger:dagger:2.49")
    implementation("com.jakewharton.rx3:replaying-share-kotlin:3.0.0")
    implementation("com.jakewharton.timber:timber:5.0.1")
    implementation("com.squareup.moshi:moshi:1.14.0")
    implementation("com.squareup.moshi:moshi-adapters:1.14.0")
    implementation("com.squareup.okhttp3:logging-interceptor:4.10.0")
    implementation("com.squareup.okhttp3:okhttp:4.11.0")
    implementation("com.squareup.okio:okio:3.2.0")
    implementation("com.squareup.retrofit2:converter-moshi:2.9.0")
    implementation("com.squareup.retrofit2:retrofit:2.9.0")
    implementation("io.reactivex.rxjava3:rxandroid:3.0.2")
    implementation("io.reactivex.rxjava3:rxjava:3.1.6")
    implementation("io.reactivex.rxjava3:rxkotlin:3.0.1")
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk8:1.8.22")

    testImplementation("org.jetbrains.kotlin:kotlin-test")
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}
