import 'package:flutter/widgets.dart';

import 'plugin_context.dart';
import 'plugin_manifest.dart';

/// 站点插件基类
///
/// 站点内置插件与未来市场适配器共用同一接口；当前只支持可信的本地实现。
/// 这里不提供脚本加载器、网络客户端、Cookie 或凭证存储。
///
/// 新增钩子时在此追加带默认实现的方法，已有插件无需改动。
abstract class SitePlugin {
  const SitePlugin();

  /// 插件标识，对齐 Discourse 插件名，例如 `discourse-reply-cost`
  String get id;

  /// 旧实现默认声明原有三个 hook，新增行为须在描述中显式声明。
  PluginManifest get manifest => PluginManifest(
    id: id,
    name: id,
    version: '0.0.0',
    hooks: const {
      PluginHook.beforeReplySubmit,
      PluginHook.composerMinPostLength,
      PluginHook.composerCharCountWarning,
    },
  );

  /// 回复提交前钩子
  ///
  /// 对齐 Discourse 前端 `api.composerBeforeSave`：
  /// 返回 `true` 放行提交，返回 `false` 中止提交（如用户取消了确认框）。
  ///
  /// 默认放行。
  Future<bool> beforeReplySubmit(ReplySubmitContext context) async => true;

  /// 改写编辑器的最小正文字数
  ///
  /// 对齐 Discourse `api.registerValueTransformer("composer-minimum-post-length")`：
  /// [value] 是上一级算出的值(站点默认/会员优惠)，插件返回新值或原值。
  ///
  /// 默认不改写。
  int composerMinPostLength(int value, ComposerMinLengthContext context) =>
      value;

  /// 字数不足时追加在计数器后的警告文案
  ///
  /// 对齐主题组件 `CharacterCounts` 的 `showWarning`：仅正文计数器、
  /// 仅在未达下限时显示。返回 null 表示不追加。
  ///
  /// 传入 [context] 而不用全局 `S.current`：计数器可能渲染在主
  /// navigator 树以外（如弹层、测试环境），那时 `navigatorKey.currentContext`
  /// 为 null 会直接断言失败。
  String? composerCharCountWarning(BuildContext context) => null;

  /// 仅修改客户端展示的正文，不修改发帖的 raw 或向站点写入数据。
  String transformPostContent(String html, PostContentContext context) => html;

  /// 内容链接导航前可改写目标或返回 null 取消，之后仍执行核心链接安全检查。
  Future<String?> beforeOpenLink(LinkNavigationContext context) async =>
      context.url;
}
