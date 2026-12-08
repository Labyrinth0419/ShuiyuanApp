import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/site_customization.dart';
import '../config/site_config.dart';
import '../constants.dart';
import '../plugins/plugin_context.dart';
import '../plugins/plugin_registry.dart';
import '../pages/chat/channel/chat_channel_page.dart';
import '../pages/category_topics_page.dart';
import '../pages/tag_topics_page.dart';
import '../models/category.dart';
import '../pages/image_viewer_page.dart';
import '../pages/webview_page.dart';
import '../providers/preferences_provider.dart';
import '../providers/category_provider.dart';
import '../providers/selected_topic_provider.dart';
import '../services/discourse/discourse_service.dart';
import '../widgets/common/external_link_confirm_dialog.dart';
import '../widgets/content/discourse_html_content/image_utils.dart';
import '../widgets/layout/home_workspace_scope.dart';
import 'discourse_url_parser.dart';
import 'link_security.dart';
import 'url_helper.dart';

const _browserChannel = MethodChannel('com.github.labyrinth0419.shuiyuanapp/browser');

/// 检查 URL 是否属于站点内部链接（主域名或子域名）
bool isInternalUrl(Uri uri) {
  final baseUri = Uri.tryParse(AppConstants.baseUrl);
  if (baseUri == null) return false;

  if (!SiteConfig.isForumUri(uri)) return false;

  return UrlHelper.samePrefix(uri.toString());
}

/// 检查 URL 是否属于站点内部链接（字符串版本，支持相对路径）
bool isInternalUrlString(String url) {
  if (url.startsWith('/') && !url.startsWith('//')) return true;
  final uri = Uri.tryParse(url.startsWith('//') ? 'https:$url' : url);
  if (uri == null) return false;
  return isInternalUrl(uri);
}

bool _isUploadLink(String url) {
  return url.contains('/uploads/') ||
      url.contains('/secure-uploads/') ||
      url.contains('/secure-media-uploads/');
}

/// 严格按扩展名判断图片链接(不像 [DiscourseImageUtils.isImageUrl] 那样
/// 靠路径包含 `/uploads/`/`/original/` 兜底——那个宽松判据是为了在 DOM
/// 里找 lightbox 链接,误判无害;这里要拦截"点了就直接开查看器"的链接,
/// 误判会把 PDF/zip 等非图片附件也当图片打开,必须严格。
bool _isImageLinkUrl(String url) {
  final path = Uri.tryParse(url)?.path.toLowerCase() ?? url.toLowerCase();
  const exts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.avif'];
  return exts.any(path.endsWith);
}

/// 打开外部链接
///
/// 根据用户偏好决定使用内置浏览器还是外部浏览器
/// 如果启用了链接安全检查，会根据链接风险等级显示确认对话框
Future<void> launchExternalLink(
  BuildContext context,
  String url, {
  bool preferInApp = false,
}) async {
  if (url.isEmpty) return;
  final uri = Uri.tryParse(url);
  if (uri == null) return;

  // 链接安全检查
  final config = AppConstants.siteCustomization.linkSecurityConfig;
  if (config != null && config.enableExitConfirmation) {
    final riskLevel = LinkSecurity.checkUrl(url, config);

    switch (riskLevel) {
      case LinkRiskLevel.internal:
      case LinkRiskLevel.trusted:
        // 内部或信任链接，直接打开
        break;
      case LinkRiskLevel.blocked:
        // 阻止链接，显示阻止提示
        await showLinkBlockedDialog(context, url);
        return;
      case LinkRiskLevel.normal:
      case LinkRiskLevel.risky:
      case LinkRiskLevel.dangerous:
        // 需要确认的链接，显示确认对话框
        final confirmed = await showExternalLinkConfirmDialog(
          context,
          url,
          riskLevel,
        );
        if (confirmed != true) return;
        break;
    }
  }

  // 安全确认对话框关闭时，原帖子/页面可能已经被滚动回收或导航销毁。
  if (!context.mounted) return;

  final prefs = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(preferencesProvider);
  if ((preferInApp || prefs.openExternalLinksInAppBrowser) &&
      (uri.scheme == 'http' || uri.scheme == 'https')) {
    WebViewPage.open(context, url);
    return;
  }

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// 与话题标题下的标签一致：双栏替换列表，单栏保留返回栈。
void openForumTag(BuildContext context, String tag) {
  final workspace = HomeWorkspaceScope.maybeOf(context);
  if (workspace != null) {
    workspace.onShowTag(tag);
  } else {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TagTopicsPage(tagName: tag),
    ));
  }
}

/// 打开内容中的链接（统一入口）
///
/// 处理所有类型的链接：
/// - 用户链接 /u/username → 打开用户页面
/// - 话题链接 /t/topic/123 → 调用 onInternalLinkTap 或用 WebView 打开
/// - 图片直链（站点域名/CDN/S3 CDN）→ 内置查看器直接打开，对齐网页端
/// - 附件链接 /uploads/ → 外部浏览器打开
/// - 站点内部链接（主域名或子域名）→ 内置浏览器
/// - Email 链接 → 外部邮件客户端
/// - 外部链接 → 根据用户偏好决定
Future<void> launchContentLink(
  BuildContext context,
  String url, {
  void Function(int topicId, String? topicSlug, int? postNumber)?
  onInternalLinkTap,
  void Function(String url)? onDownloadAttachment,
  bool preferInApp = false,
}) async {
  if (url.isEmpty) return;
  if (url.startsWith('upload://')) {
    url = await DiscourseService().resolveShortUrlForLink(url) ?? url;
    // 短链解析期间列表项可能已离开缓存范围并被销毁，不能再使用旧 context。
    if (!context.mounted) return;
  }

  final target = await PluginRegistry.runBeforeOpenLink(
    LinkNavigationContext(context: context, url: url),
  );
  if (target == null || !context.mounted) return;
  url = target;
  final targetUri = Uri.tryParse(url);
  if (targetUri == null ||
      const {'javascript', 'file', 'data'}.contains(targetUri.scheme)) {
    return;
  }

  // 1. 识别用户链接 /u/username
  final userInfo = DiscourseUrlParser.parseUser(url);
  if (userInfo != null && isInternalUrlString(url)) {
    EmbeddedStackScope.openProfile(context, userInfo.username);
    return;
  }

  final workspace = HomeWorkspaceScope.maybeOf(context);
  if (isInternalUrlString(url)) {
    if (workspace != null && DiscourseUrlParser.isHomepage(url)) {
      workspace.onShowFeed();
      return;
    }
    final tag = DiscourseUrlParser.parseTag(url);
    if (tag != null) {
      openForumTag(context, tag);
      return;
    }
    final info = DiscourseUrlParser.parseCategory(url);
    if (info != null) {
      final container = ProviderScope.containerOf(context, listen: false);
      Map<int, Category>? categories = container.read(categoryMapProvider).value;
      if (categories == null) {
        try {
          final list = await container.read(categoriesProvider.future);
          categories = {for (final c in list) c.id: c};
        } catch (_) {
          // 无法取得可见分区时，仍允许官网处理原始链接。
        }
        if (!context.mounted) return;
      }
      final category = info.resolve(categories ?? const {});
      if (category != null) {
        if (workspace != null) {
          workspace.onShowCategory(category);
        } else {
          Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => CategoryTopicsPage(category: category),
          ));
        }
        return;
      }
    }
  }

  // 2. 聊天链接(/chat/c/...):进原生频道页,消息 id 作定位锚点。
  //    必须在话题分支之前——thread 形态 /chat/c/-/:cid/t/:tid/:mid 里的
  //    "/t/数字" 会被话题正则误命中抢走
  final chatInfo = DiscourseUrlParser.parseChat(url);
  if (chatInfo != null && isInternalUrlString(url)) {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatChannelPage(
          channelId: chatInfo.channelId,
          threadId: chatInfo.threadId,
          initialMessageId: chatInfo.messageId,
        ),
      ),
    );
    return;
  }

  // 3. 解析话题链接
  final topicInfo = DiscourseUrlParser.parseTopic(url);
  if (topicInfo != null && isInternalUrlString(url)) {
    if (onInternalLinkTap != null) {
      onInternalLinkTap(
        topicInfo.topicId,
        topicInfo.slug,
        topicInfo.postNumber,
      );
      return;
    }
    // 没有回调时用 WebView 打开
    final fullUrl = UrlHelper.resolveUrl(url);
    WebViewPage.open(context, fullUrl);
    return;
  }


  // 3. 图片直链(站点自己的域名/CDN/S3 CDN)→ 直接用内置查看器打开,
  //    与网页端一致(点图直接看大图,不当"外部链接"走离站确认弹窗)。
  //    只信任站点自己配置的域名——不是随便一个图片后缀的外链都放行。
  if (_isImageLinkUrl(url)) {
    final fullUrl = UrlHelper.resolveUrlWithCdn(
      isInternalUrlString(url) ? UrlHelper.resolveUrl(url) : url,
    );
    final uri = Uri.tryParse(fullUrl);
    if (uri != null && UrlHelper.isTrustedImageHost(uri)) {
      await ImageViewerPage.open(context, DiscourseImageUtils.getOriginalUrl(fullUrl));
      return;
    }
  }

  // 4. 附件链接：优先使用内置下载，回退外部浏览器
  if (_isUploadLink(url) && isInternalUrlString(url)) {
    final fullUrl = UrlHelper.resolveUrl(url);
    if (onDownloadAttachment != null) {
      onDownloadAttachment(fullUrl);
    } else {
      final uri = Uri.tryParse(fullUrl);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
    return;
  }

  // 5. Email 链接
  if (url.startsWith('mailto:')) {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return;
  }

  // 6. 站点内部链接（主域名或子域名、相对路径）→ 内置浏览器
  if (isInternalUrlString(url)) {
    final fullUrl = UrlHelper.resolveUrl(url);
    WebViewPage.open(context, fullUrl);
    return;
  }

  // 7. 外部链接 → 根据用户偏好决定
  await launchExternalLink(context, url, preferInApp: preferInApp);
}

/// 强制在外部浏览器打开链接，绕过 App Links
///
/// 在 Android 上通过原生代码排除自己的应用，直接用外部浏览器打开，
/// 避免被应用的 intent-filter 拦截导致链接又回到应用本身。
Future<bool> launchInExternalBrowser(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;

  if (Platform.isAndroid) {
    try {
      final result = await _browserChannel.invokeMethod<bool>('openInBrowser', {
        'url': url,
      });
      return result ?? false;
    } catch (e) {
      debugPrint('[LinkLauncher] Failed to launch browser: $e');
      // 回退到 url_launcher
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
      return false;
    }
  } else {
    // iOS 和其他平台使用 url_launcher
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }
}
