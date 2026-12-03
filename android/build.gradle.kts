import org.jetbrains.kotlin.gradle.dsl.JvmTarget

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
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

    if (name in setOf("irondash_engine_context", "super_native_extensions")) {
        apply(from = rootProject.file("cargokit-gradle9.gradle"))
    }

    // Flutter 3.44 会给库模块补上旧 KGP，与内置 Kotlin 不能同时应用。
    if (project.name in setOf(
        "image_picker_android",
        "record_android",
        "screen_brightness_android",
        "shared_preferences_android",
        "url_launcher_android",
        "video_player_android",
    )) {
        pluginManager.withPlugin("com.android.library") {
            pluginManager.apply("org.jetbrains.kotlin.android")
        }
    }

    // 旧插件固定了 SDK 31，但当前 AndroidX 元数据要求更高版本。只提高编译 SDK，不更改 minSdk。
    pluginManager.withPlugin("com.android.library") {
        extensions.getByType<com.android.build.api.variant.LibraryAndroidComponentsExtension>()
            .finalizeDsl { dsl ->
                dsl.compileSdk?.let { if (it < 36) dsl.compileSdk = 36 }
            }
    }

    // 统一 Java/Kotlin 编译目标为 17，避免第三方插件默认目标不同。
    // 解决部分插件（如 flutter_avif_android 声明 Java 11、audio_session 声明 Kotlin 11）导致的
    // "Inconsistent JVM Target Compatibility" 构建失败。
    // 必须在 evaluationDependsOn 之前注册 afterEvaluate，否则项目已评估完无法再 hook。
    afterEvaluate {
        // 1. 通过反射修改 android extension 的 compileOptions，避免 AGP import 依赖
        extensions.findByName("android")?.let { androidExt ->
            try {
                val compileOptions = androidExt.javaClass
                    .getMethod("getCompileOptions")
                    .invoke(androidExt)
                compileOptions.javaClass
                    .getMethod("setSourceCompatibility", Any::class.java)
                    .invoke(compileOptions, JavaVersion.VERSION_17)
                compileOptions.javaClass
                    .getMethod("setTargetCompatibility", Any::class.java)
                    .invoke(compileOptions, JavaVersion.VERSION_17)
            } catch (_: Exception) {
                // 非 Android 子项目，跳过
            }
        }
        // 2. 兜底：直接覆盖 JavaCompile task 的 target
        tasks.withType<JavaCompile>().configureEach {
            sourceCompatibility = JavaVersion.VERSION_17.toString()
            targetCompatibility = JavaVersion.VERSION_17.toString()
        }
        // 3. 兜底：覆盖 Kotlin compile task 的 jvmTarget（task 名形如 compileReleaseKotlin）
        //    使用公共 compilerOptions 属性，兼容 KGP 与内置 Kotlin 的编译任务。
        tasks.matching {
            it.name.startsWith("compile") && it.name.endsWith("Kotlin")
        }.configureEach {
            val task = this
            try {
                val compilerOptions = task.javaClass
                    .getMethod("getCompilerOptions")
                    .invoke(task)
                @Suppress("UNCHECKED_CAST")
                val jvmTarget = compilerOptions.javaClass
                    .getMethod("getJvmTarget")
                    .invoke(compilerOptions) as Property<JvmTarget>
                jvmTarget.set(JvmTarget.JVM_17)
            } catch (_: Exception) {
                // 不是 Kotlin compile task 或 API 不可用，跳过
            }
        }

        // 4. flutter_avif_android 3.1.0 同时存在 FlutterAvifPlugin.java 和 .kt
        //    新版 Kotlin compiler 会报 Redeclaration 错误。在编译前删除多余的 Java 版。
        if (project.name == "flutter_avif_android") {
            val patchTask = tasks.register("patchFlutterAvifPluginRedeclaration") {
                doFirst {
                    val javaFile = file(
                        "src/main/java/com/teknorota/flutter_avif/FlutterAvifPlugin.java"
                    )
                    if (javaFile.exists()) {
                        javaFile.delete()
                        logger.lifecycle(
                            "Patched flutter_avif_android: removed duplicate ${javaFile.name}"
                        )
                    }
                }
            }
            tasks.matching { it.name.startsWith("compile") }.configureEach {
                dependsOn(patchTask)
            }
        }

        // 5. quickjs_engine 0.1.1 的 CMake 漏链 NDK liblog,bridge 源码却用
        //    __android_log_print → arm64 release 链接 undefined symbol。
        //    经 gradle 给 CMake 注入链接参数补 -llog,不改 pub 缓存内容。
        if (project.name == "quickjs_engine") {
            extensions.findByName("android")?.let { androidExt ->
                try {
                    val defaultConfig = androidExt.javaClass
                        .getMethod("getDefaultConfig")
                        .invoke(androidExt)
                    val externalNativeBuild = defaultConfig.javaClass
                        .getMethod("getExternalNativeBuild")
                        .invoke(defaultConfig)
                    val cmake = externalNativeBuild.javaClass
                        .getMethod("getCmake")
                        .invoke(externalNativeBuild)
                    @Suppress("UNCHECKED_CAST")
                    val arguments = cmake.javaClass
                        .getMethod("getArguments")
                        .invoke(cmake) as MutableList<String>
                    arguments.add("-DCMAKE_SHARED_LINKER_FLAGS=-llog")
                    logger.lifecycle("Patched quickjs_engine: link NDK liblog")
                } catch (e: Exception) {
                    logger.warn("quickjs_engine liblog patch failed: $e")
                }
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
