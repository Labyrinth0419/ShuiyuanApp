# 水源社区客户端

面向 [上海交通大学水源社区](https://shuiyuan.sjtu.edu.cn/) 的非官方 Flutter 客户端，基于 [FluxDO](https://github.com/Lingyan000/fluxdo) 改造，沿用 GPL-3.0 协议。

## 本分支的适配

- 论坛地址统一为 `https://shuiyuan.sjtu.edu.cn`。
- 登录走站点原始的交我办 / jAccount 统一认证，不在客户端收集统一认证密码。
- 保留话题、回复、搜索、书签、通知、聊天、编辑器等通用 Discourse 功能。
- 删除 Linux.do 的积分、CDK、打赏、Connect 统计、专属插件与指纹登录实现。
- 显示名称为“水源社区”，各平台应用标识中的 `fluxdo` 段改为 `shuiyuanapp`，使用水源官方图标。
- 媒体按站点扩展名白名单及体积限制上传，不再伪装成 `.xz`。
- 保留并扩展客户端插件接口；本次不包含插件市场、下载器或动态代码执行。

详细适配说明见 [水源适配](docs/shuiyuan-adaptation.md)，插件接口见 [插件开发](docs/plugins.md)，测试与构建结果见 [验证记录](docs/shuiyuan-validation.md)。

## 开发

需要仓库 `.fvmrc` 指定的 **Flutter 3.44.8**、Rust 工具链，以及目标平台的原生构建工具。

```powershell
git submodule update --init --recursive
flutter pub get --enforce-lockfile --no-example
dart run tool/gen_l10n.dart
flutter run -d windows
```

也可沿用项目的 `just` / Dart 包装入口，参见 [开发环境](docs/development.md)。

```powershell
flutter test --no-pub
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test
```

可选的真实站点验证见 `test/integration/shuiyuan_readonly_smoke_test.dart`。它仅在显式设置进程环境变量 `SHUIYUAN_COOKIE` 时运行，仅发起 GET 请求；不要将 Cookie 提交到 Git、写入配置文件或发布到日志。

## 图标与发布

图标来源为水源站点公开的 `logo_small` 和 `apple_touch_icon`。更新源资源后，可使用已安装 Pillow 的 Python 重新生成各平台图标：

```powershell
python tool/generate_shuiyuan_icons.py
```

目前只发布 Windows x64 和 Android 安装包，下载见 [ShuiyuanApp Releases](https://github.com/Labyrinth0419/ShuiyuanApp/releases)，问题反馈请到[本仓库的 Issues](https://github.com/Labyrinth0419/ShuiyuanApp/issues)。本地构建默认不检查更新；如需启用，请指定本项目而非上游仓库：

```powershell
flutter build windows --dart-define=SHUIYUAN_UPDATE_REPOSITORY=Labyrinth0419/ShuiyuanApp
```

Android 普通深链使用水源域名；客户端无法自行建立服务端的 App Links / Universal Links 信任关系。安装、签名和实际 SSO 交互仍需在目标设备上验证。

## 声明

本项目与水源社区、上海交通大学及 FluxDO 上游均无官方隶属关系。感谢 FluxDO 上游与各开源组件的贡献者；源代码及衍生修改遵循 [GPL-3.0](LICENSE)。
