# Android 工具链与 Kotlin 分模块迁移

## 当前配置

- Android Gradle Plugin：9.4.1，2026-10-14 查询 Google Maven 后确定的最新稳定版。
- Gradle Wrapper：9.6.0（bin 分发包）。
- JDK：17。
- 本次检查使用 Flutter 3.44.8；内置 Kotlin 迁移的最低 Flutter 版本为 3.44。
- 应用包名：`com.github.labyrinth0419.shuiyuanapp`。

## 为什么保留兼容开关

项目采用 Google 官方的分模块迁移方案，并未全量重写第三方插件：

```properties
android.builtInKotlin=false
android.newDsl=false
```

`android.builtInKotlin=false` 只关闭自动为所有模块启用内置 Kotlin，不代表应用仍使用旧 KGP。以下模块显式应用 `com.android.built-in-kotlin`：

- `app`：在模块的 `plugins` 中声明。
- `image_picker_android`、`record_android`、`screen_brightness_android`：通过根构建脚本的 Android library 插件回调应用，保证 Kotlin DSL 访问器生成前已有 Kotlin 扩展。

其他尚未迁移的插件保留原来的 Kotlin Gradle Plugin（KGP）。因此 `settings.gradle.kts` 暂时保留 KGP 声明；不修改全局 Pub 缓存，不升级无关 Pub 依赖。

`android.newDsl=false` 保留第三方插件和 Flutter 的旧 Android DSL／variant API。这两个兼容开关会在 AGP 10 移除；当前的弃用警告不应通过关闭内置 Kotlin 的模块插件来处理。

根构建脚本通过公共 `compilerOptions.jvmTarget` 属性统一编译任务目标为 JVM 17，兼容内置 Kotlin 和旧 KGP。`kotlin.incremental=false` 继续用于避免 Windows 仓库与 Pub 缓存跨磁盘时的增量缓存异常。

## 迁移配置验证

在项目根目录使用 PowerShell：

```powershell
Push-Location android
try {
    .\gradlew.bat ":app:verifyShuiyuanKotlinMigration" `
        --init-script "..\tool\verify_android_kotlin_migration.gradle" `
        --offline --configure-on-demand --console=plain --no-daemon --max-workers=4
} finally {
    Pop-Location
}
```

该检查断言实际加载的 Gradle／AGP 版本、四个模块的内置 Kotlin 插件、没有与旧 KGP 同时应用，以及 release Kotlin 编译任务的 JVM 17 目标。它不编译完整 APK，也不代表所有旧插件和设备运行验证已通过。第一次下载工具链依赖时可去掉 `--offline`。

Windows C／D 跨盘环境下，Gradle 9.6 的插件 `tasks` 报告曾出现 `'other' has different root`。定向检查不依赖任务报告；这个限制与之前的 Kotlin DSL 未解析错误不同。

## 手动构建

确保当前终端使用 Flutter 3.44 或更新的兼容 SDK、JDK 17，以及可访问 Google Maven 的网络。然后执行：

```powershell
flutter build apk --release --target-platform=android-arm64 --no-pub
```

首次使用新工具链仍需下载依赖。APK 预期路径为 `build\app\outputs\flutter-apk\app-release.apk`。本次迁移验证不包含完整 APK 构建或 ADB 安装。

## 官方依据

- [Google Maven AGP 版本列表](https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/maven-metadata.xml)
- [AGP 兼容要求](https://developer.android.com/build/releases/gradle-plugin)
- [内置 Kotlin 迁移及分模块方案](https://developer.android.com/build/migrate-to-built-in-kotlin)
- [Flutter 应用内置 Kotlin 迁移](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers)
