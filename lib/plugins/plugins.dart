// 插件宿主与市场适配器共用的版本化接口；不包含动态执行或下载实现。
export 'plugin_context.dart'
    show
        TopicPluginContext,
        ReplySubmitContext,
        ComposerMinLengthContext,
        PostContentContext,
        LinkNavigationContext;
export 'plugin_manifest.dart' show PluginManifest, PluginHook, RegisteredPlugin;
export 'plugin_registry.dart' show PluginRegistry;
export 'site_plugin.dart' show SitePlugin;
export 'topic_plugin_data.dart' show TopicPluginData;
