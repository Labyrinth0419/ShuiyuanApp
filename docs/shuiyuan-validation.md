# 水源适配验证记录

## 环境

- Windows x64。
- 项目指定 Flutter 3.44.8 / Dart 3.12.2。
- 使用临时 SDK，不替换全局 Flutter 安装。
- `pubspec.lock` 保持原始内容，通过 `pub get --enforce-lockfile --no-example` 准备根工作区。
- 子模块使用仓库锁定的提交。

## 已通过

### 站点和插件专项

最初的 59 项专项回归全部通过，覆盖：

- 水源站点身份、严格主机名与端口边界。
- 深链、剪贴板和扫码协议。
- 旧式预加载 HTML 与水源的 S3 地址。
- 图片 / 附件限制、媒体白名单、媒体短链。
- API v1 插件描述及序列化、注册 / 启停 / 卸载通知。
- 声明式 hook、调用快照、异常隔离、正文变换及链接安全。

随后发现并修复搜索框的旧站正则、旧缓存的备份排除规则以及插件通知的静态分析警告；相关搜索、备份及插件测试共 14 项再次通过。

### 真实站点只读验证

`test/integration/shuiyuan_readonly_smoke_test.dart` 通过授权 Cookie 验证：

- `GET /session/current.json` 返回有效会话。
- `GET /site.json` 返回 jAccount 认证提供者。
- `GET /latest.json` 可被本项目的 `TopicListResponse` 解析。

Cookie 只通过子进程环境变量传递，不写入仓库、不打印返回的用户内容，测试结束后清除进程变量。未执行登录确认、发帖、投票、上传或其他写操作。

### 应用静态分析

```powershell
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test
```

退出码 0，无 error。仍存在原有诊断：`vpn_auto_toggle_service.dart` 的未使用字段，以及既有风格类 info。未顺手修改无关模块以消除这些诊断。

### Windows 发布构建

```powershell
flutter build windows --release --no-pub
```

退出码 0。

产物：`build/windows/x64/runner/Release/shuiyuanapp.exe`。

版本资源确认：

- FileDescription：水源社区。
- ProductName：水源社区。
- OriginalFilename：shuiyuanapp.exe。
- FileVersion：0.2.28+2026090421。

分发时必须携带整个 `Release` 目录中的 DLL 和 `data`，不能只复制 exe。

初次构建缺少 NuGet，在临时工具目录提供官方、签名有效的 NuGet 后解决。大量原生 WebView 代码初次编译超出单次构建时限，使用并行 CMake 目标完成编译后，正常 Flutter 发布构建成功。未更新 Flutter 依赖版本。

## 完整测试仍有既有失败

```powershell
flutter test --no-pub --concurrency=4
```

最终结果：**923 项通过、2 项跳过、15 项失败**。跳过项包含未提供环境变量时的真实站点测试；该测试另外单独运行并通过。

失败分布：

| 文件 | 失败数 |
| --- | ---: |
| `test/pages/bookmarks/bookmarks_list_content_test.dart` | 5 |
| `test/pages/bookmarks/bookmarks_page_test.dart` | 7 |
| `test/widgets/markdown_editor/debug_voice_sample_test.dart` | 1 |
| `test/widgets/topic/topic_item_builder_middle_click_test.dart` | 1 |
| `test/widgets/viewer_hero_rect_tween_coverage_test.dart` | 1 |

在原始提交 `e1bd839e` 的独立 worktree、相同 SDK / 锁文件 / Windows 环境中运行以上五个测试文件，**同样复现全部 15 项失败**。因此本次没有把这些测试或其业务模块修改成“表面全绿”，也不把它们未经证实归因于某一个环境因素。

完整测试尚未全绿，仍需单独处理上游的书签 UI、调试语音、鼠标交互和查看器覆盖检查问题。

## 尚需人工或其他平台验证

- 交我办 / jAccount 的真人交互、回跳与用户取消场景。
- 真实账号下的发帖、上传、通知，以及应用完整 UI 行为。
- Android、iOS、macOS、Linux 的实际构建、签名和设备运行。
- App Links / Universal Links 的服务器关联文件与安装后唤起行为。

这些项目不能由 API 只读测试或 Windows 编译结果代替。
