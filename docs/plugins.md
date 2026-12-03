# 客户端插件扩展接口（API v1）

本次预留的是**插件宿主接口**，不是已完成的插件市场。当前仅支持编译进应用的可信 Dart 实现，不下载或执行用户脚本。

统一入口：`package:shuiyuanapp/plugins/plugins.dart`。

## 插件描述与注册

`PluginManifest` 包含：

- `id`：稳定标识，允许小写字母、数字、点、下划线和连字符，以小写字母开头。
- `name`、`version`：供市场或设置页显示。
- `apiVersion`：当前为 `1`，不兼容的版本在注册时拒绝。
- `hooks`：显式声明参与的行为。该集合是不可修改的副本。

宿主可调用：

```dart
PluginRegistry.register(plugin, enabled: true);
PluginRegistry.setEnabled(plugin.id, false);
PluginRegistry.unregister(plugin.id);
final snapshots = PluginRegistry.installedPlugins;
PluginRegistry.changes.addListener(refreshPluginList);
```

同名插件不能重复注册。内置插件只能停用，不能通过卸载接口移除；水源默认没有内置专属插件。状态快照和执行列表均不可修改。

注册、启停状态目前只保存在进程内。后续市场适配器负责持久化安装记录、用户同意、加载与卸载，恢复时重新调用这些接口。`changes` 可用于刷新插件列表或主动重新加载内容；不会自动重建所有业务页面。

## 已接入的 hook

| 描述中的 hook | 实现方法 | 调用位置与失败策略 |
| --- | --- | --- |
| `beforeReplySubmit` | `beforeReplySubmit` | 现有回复提交入口；返回 false 或抛异常时阻止提交 |
| `composerMinPostLength` | `composerMinPostLength` | 编辑器字数规则；异常或超出合法范围时保留上一结果 |
| `composerCharCountWarning` | `composerCharCountWarning` | 字数提示；取第一个非空提示，异常时继续下一插件 |
| `postContent` | `transformPostContent` | `Post.fromJson` 正文展示；异常时保留上一结果 |
| `linkNavigation` | `beforeOpenLink` | `launchContentLink`；可改写目标或取消，异常时取消导航 |

保留原有三个 hook 的默认声明，便于既有本地插件迁移；正文和链接 hook 必须显式声明才会执行。

- 顺序为站点内置插件、随后按注册顺序的本地插件。
- 单次调用先取得参与插件的快照；执行中启停或卸载影响下一次调用，不打断当前链。
- 异步 UI hook 会检查 `BuildContext.mounted`，页面已销毁则停止。
- 插件异常按类型、标识和调用栈报告，不把异常中可能含有的用户正文写入诊断。
- 正文 hook 不改写原始 JSON，也不改变提交给服务端的 raw；变换发生在模型解析时。停用后需要重新解析或重新加载内容，已显示的模型不会自动回滚。
- 链接改写之后仍走核心域名识别、外链确认和导航策略，`javascript:`、`file:`、`data:` 不允许导航。登录认证和 API 请求不通过此内容链接 hook。

## 一个最小插件

```dart
import 'package:shuiyuanapp/plugins/plugins.dart';

class LocalNoticePlugin extends SitePlugin {
  const LocalNoticePlugin();

  @override
  String get id => 'local-notice';

  @override
  PluginManifest get manifest => PluginManifest(
    id: id,
    name: '本地阅读提示',
    version: '1.0.0',
    hooks: const {PluginHook.postContent},
  );

  @override
  String transformPostContent(String html, PostContentContext context) =>
      '$html<p>本地阅读提示：请遵守水源社区准则。</p>';
}
```

该示例只是客户端展示变换，不访问网络、不更改服务器帖子，不建议把账号级或站点专属判断重新写进核心流程。

## 安全边界与后续市场工作

**这些接口不是沙箱。** 编译进应用的 Dart 插件与应用同样可信，虽然上下文不主动传入 Cookie、密钥或 HTTP 客户端，但它仍可能调用其他应用代码。不能把未经审查的任意第三方 Dart 代码当成“有安全权限隔离的市场插件”。

后续动态市场需要单独设计并实现：

1. 市场索引、下载、签名或完整性校验与版本兼容性检查。
2. 执行环境与跨平台沙箱，不能直接以动态 Dart 代码替代。
3. 对正文、私信、链接、存储和网络等能力的显式授权；`hooks` 仅用于分发，不是权限系统。
4. 超时、取消、资源限制、崩溃隔离和升级回滚。
5. 安装记录、启停设置、迁移和卸载清理。
6. 保留核心登录、CSRF、域名及 Cookie 安全策略，不能靠插件绕过服务器权限或白名单。

未来加载器可以提供实现 `SitePlugin` 的适配对象，将沙箱中的 hook 结果映射回上述接口；本次没有绑定具体脚本语言、下载协议或市场服务商。
