import java.io.File
import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("com.android.built-in-kotlin")
    // Flutter 需要在 Android 和内置 Kotlin 插件之后应用。
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") apply false
    id("com.google.firebase.crashlytics") apply false
}

val waterApplicationId = "com.github.labyrinth0419.shuiyuanapp"
val firebaseConfigFile = file("google-services.json")
val hasFirebaseConfig = firebaseConfigFile.exists() && runCatching {
    val config = groovy.json.JsonSlurper().parse(firebaseConfigFile) as? Map<*, *>
    val clients = config?.get("client") as? List<*>
    clients?.any { client ->
        val info = (client as? Map<*, *>)?.get("client_info") as? Map<*, *>
        val androidInfo = info?.get("android_client_info") as? Map<*, *>
        androidInfo?.get("package_name") == waterApplicationId
    } == true
}.getOrDefault(false)

// 不能将改包名后的客户端连接到上游的 Firebase 项目。
if (hasFirebaseConfig) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

fun Properties.readNonBlank(name: String): String? =
    getProperty(name)?.trim()?.takeIf { it.isNotEmpty() }

fun resolveStoreFile(pathValue: String?): File? {
    val normalized = pathValue?.trim()?.takeIf { it.isNotEmpty() } ?: return null
    val directFile = File(normalized)
    if (directFile.isAbsolute) {
        return directFile
    }

    val candidates = linkedSetOf(
        file(normalized),
        rootProject.file(normalized),
    )
    return candidates.firstOrNull { it.exists() } ?: candidates.firstOrNull()
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        load(keystorePropertiesFile.inputStream())
    }
}
val releaseKeyAlias = keystoreProperties.readNonBlank("keyAlias")
val releaseKeyPassword = keystoreProperties.readNonBlank("keyPassword")
val releaseStorePassword = keystoreProperties.readNonBlank("storePassword")
val releaseStoreFile = resolveStoreFile(keystoreProperties.readNonBlank("storeFile"))
val hasReleaseSigning =
    releaseKeyAlias != null &&
    releaseKeyPassword != null &&
    releaseStorePassword != null &&
    releaseStoreFile?.exists() == true
val releaseBuildSigningName = if (hasReleaseSigning) "release" else "debug"

println(
    if (hasReleaseSigning) {
        "Android local signing: using ${releaseStoreFile?.path} for debug/profile/release"
    } else {
        "Android local signing: incomplete config, debug uses default debug signing and profile/release fallback to debug signing"
    }
)

android {
    namespace = waterApplicationId
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = waterApplicationId
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(releaseBuildSigningName)
            // NDK 符号上传:不开的话 libflutter.so / libapp.so 的 native 崩溃在
            // Crashlytics 里只有裸地址(blameFrame: address: '5148676'),栈帧全空,
            // 完全无法归因 —— 而 native 崩溃正是当前最大头的崩溃来源。
            if (hasFirebaseConfig) {
                configure<com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension> {
                    nativeSymbolUploadEnabled = true
                    unstrippedNativeLibsDir = file("build/intermediates/merged_native_libs/release/out/lib")
                }
            }
        }

        debug {
            signingConfig = signingConfigs.getByName(releaseBuildSigningName)
        }

        getByName("profile") {
            signingConfig = signingConfigs.getByName(releaseBuildSigningName)
        }
    }

    // 显式根据构建目标过滤 ABI，防止 Cronet 等原生库引入不需要的架构
    val targetPlatform = project.findProperty("target-platform") as? String
    println("Target Platform: $targetPlatform")
    if (targetPlatform != null) {
        val targetAbi = when (targetPlatform) {
            "android-arm" -> "armeabi-v7a"
            "android-arm64" -> "arm64-v8a"
            "android-x64" -> "x86_64"
            else -> null
        }

        if (targetAbi != null) {
            println("Configuring build for ABI: $targetAbi")
            defaultConfig {
                ndk {
                    abiFilters.add(targetAbi)
                }
            }
            
            // 强制排除非目标架构的 so 文件 (针对 Cronet 等不服从 abiFilters 的库)
            packaging {
                jniLibs {
                    val allAbis = listOf("armeabi-v7a", "arm64-v8a", "x86_64", "x86")
                    allAbis.filter { it != targetAbi }.forEach { abi ->
                        excludes.add("lib/$abi/**")
                    }
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation(platform("com.google.firebase:firebase-bom:33.14.0"))
    implementation("com.google.firebase:firebase-crashlytics-ndk")
    implementation("com.google.firebase:firebase-analytics")
    implementation("org.json:json:20240303")
    implementation("androidx.webkit:webkit:1.15.0")
    // 超出站点限制时使用系统 MediaCodec 压缩，避免引入额外编码器。
    implementation("androidx.media3:media3-transformer:1.10.1")
    implementation("androidx.media3:media3-effect:1.10.1")
    implementation("androidx.media3:media3-common:1.10.1")
}
