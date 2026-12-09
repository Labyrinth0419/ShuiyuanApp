import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_icons/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/dom.dart' as dom;
import '../../../../services/discourse_cache_manager.dart';
import '../../../../services/onebox_video_preview.dart';
import '../../../../utils/link_launcher.dart';
import '../../../../utils/shuiyuan_onebox.dart';
import '../../../media_player/video/bilibili_video_player.dart';
import 'iframe_builder.dart';
import 'onebox/onebox_base.dart';

/// 从 HTML element 提取懒加载视频属性
class _LazyVideoAttributes {
  final String provider;
  final String videoId;
  final String title;
  final String thumbnailUrl;
  final String startTime;
  final String url;
  final OneboxVideo? linkedVideo;
  final bool needsPreview;
  final String description;

  _LazyVideoAttributes({
    required this.provider,
    required this.videoId,
    required this.title,
    required this.thumbnailUrl,
    required this.startTime,
    required this.url,
    this.linkedVideo,
    this.needsPreview = false,
    this.description = '',
  });

  /// 构建嵌入 iframe URL（与 Discourse lazy-iframe 组件一致）
  String get embedUrl {
    if (linkedVideo case final video?) return video.player.toString();
    switch (provider) {
      case 'youtube':
        final buffer = StringBuffer(
          'https://www.youtube.com/embed/$videoId?autoplay=1&rel=0',
        );
        if (startTime.isNotEmpty) {
          final seconds = _convertToSeconds(startTime);
          if (seconds > 0) buffer.write('&start=$seconds');
        }
        return buffer.toString();
      case 'vimeo':
        final separator = videoId.contains('?') ? '&' : '?';
        return 'https://player.vimeo.com/video/$videoId${separator}autoplay=1';
      case 'tiktok':
        return 'https://www.tiktok.com/embed/v2/$videoId';
      default:
        return '';
    }
  }

  /// 品牌色
  Color get brandColor => switch (provider) {
    'youtube' => const Color(0xFFFF0000),
    'bilibili' => const Color(0xFF00A1D6),
    'vimeo' => const Color(0xFF1ab7ea),
    'tiktok' => const Color(0xFF010101),
    _ => const Color(0xFF666666),
  };

  /// 将 "1h30m45s" 格式的时间转换为秒数
  static int _convertToSeconds(String time) {
    final match = RegExp(r'(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s)?').firstMatch(time);
    if (match == null) return int.tryParse(time) ?? 0;
    final h = int.tryParse(match.group(1) ?? '') ?? 0;
    final m = int.tryParse(match.group(2) ?? '') ?? 0;
    final s = int.tryParse(match.group(3) ?? '') ?? 0;
    if (h == 0 && m == 0 && s == 0) return int.tryParse(time) ?? 0;
    return h * 3600 + m * 60 + s;
  }
}

/// 构建 Discourse 懒加载视频 Widget (div.lazy-video-container)
///
/// 行为与 Discourse 网页端一致：
/// 1. 初始显示缩略图 + 播放按钮 + 标题
/// 2. 点击后原地替换为 WebView iframe 播放视频
Widget? buildLazyVideo({
  required BuildContext context,
  required ThemeData theme,
  required dynamic element,
  List<LinkCount>? linkCounts,
}) {
  final attrs = element.attributes;
  final provider = (attrs['data-provider-name'] as String?) ?? '';
  final videoId = (attrs['data-video-id'] as String?) ?? '';

  if (videoId.isEmpty) return null;

  final title = (attrs['data-video-title'] as String?) ?? '';
  final startTime = (attrs['data-video-start-time'] as String?) ?? '';

  // 提取缩略图
  final imgElement = element.querySelector('img');
  final thumbnailUrl = (imgElement?.attributes['src'] as String?) ?? '';

  // 提取链接 URL
  final titleLink =
      element.querySelector('a.title-link') ?? element.querySelector('a');
  final url = (titleLink?.attributes['href'] as String?) ?? '';

  final linkedVideo = provider == 'bilibili' ? oneboxVideoFor(url) : null;
  final videoAttrs = _LazyVideoAttributes(
    linkedVideo: linkedVideo?.provider == 'bilibili' ? linkedVideo : null,
    provider: provider,
    videoId: videoId,
    title: title,
    thumbnailUrl: thumbnailUrl,
    startTime: startTime,
    url: url,
  );

  // 提取点击数
  String? clickCount;
  if (linkCounts != null) {
    final titleLink = element.querySelector('a');
    final url = titleLink?.attributes['href'] as String? ?? '';
    if (url.isNotEmpty) {
      clickCount = extractClickCountFromOnebox(element, linkCounts: linkCounts);
    }
  }

  return _LazyVideoWidget(videoAttrs: videoAttrs, clickCount: clickCount);
}

/// 完整卡片优先沿用水源元数据；仅占位链接缺标题时才允许匿名补全。
Widget buildPlayableOnebox(
  dom.Element el,
  OneboxVideo video,
  List<LinkCount>? linkCounts,
) {
  final name = video.provider == 'youtube' ? 'YouTube' : '哔哩哔哩';
  final heading = el.querySelector('h3,h4')?.text.trim() ?? '';
  final generated = el.classes.contains('shuiyuan-link-card');
  final hasTitle =
      heading.isNotEmpty &&
      (!generated || el.attributes['data-link-label'] == 'true');
  return _LazyVideoWidget(
    key: ValueKey(video.player),
    videoAttrs: _LazyVideoAttributes(
      provider: video.provider,
      videoId: video.id,
      linkedVideo: video,
      title: hasTitle ? heading : '$name · ${video.id}',
      needsPreview: !hasTitle,
      description: el.querySelector('article p')?.text.trim() ?? '',
      thumbnailUrl: el.querySelector('img.thumbnail')?.attributes['src'] ?? '',
      startTime: '',
      url: video.page.toString(),
    ),
    clickCount: extractClickCountFromOnebox(el, linkCounts: linkCounts),
  );
}

/// 懒加载视频 StatefulWidget：缩略图 ↔ iframe 切换
class _LazyVideoWidget extends ConsumerStatefulWidget {
  final _LazyVideoAttributes videoAttrs;
  final String? clickCount;

  const _LazyVideoWidget({
    super.key,
    required this.videoAttrs,
    this.clickCount,
  });

  @override
  ConsumerState<_LazyVideoWidget> createState() => _LazyVideoWidgetState();
}

class _LazyVideoWidgetState extends ConsumerState<_LazyVideoWidget> {
  bool _isLoaded = false;

  void _loadEmbed() {
    if (!_isLoaded) {
      setState(() => _isLoaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attrs = widget.videoAttrs;

    final preview = attrs.needsPreview
        ? ref
              .watch(
                oneboxVideoPreviewProvider((
                  provider: attrs.provider,
                  id: attrs.videoId,
                )),
              )
              .value
        : null;
    final isBilibili = attrs.provider == 'bilibili';
    final rawTitle = preview?.title ?? attrs.title;
    final title = isBilibili ? _cleanBilibiliTitle(rawTitle) : rawTitle;
    final description = isBilibili
        ? _cleanBilibiliDescription(attrs.description)
        : attrs.description;
    final scheme = theme.colorScheme;
    final pic = preview?.thumbnail;
    final image = attrs.thumbnailUrl.isNotEmpty
        ? discourseImageProvider(attrs.thumbnailUrl)
        : pic == null
        ? null
        : attrs.provider == 'bilibili'
        ? discourseImageProvider(pic)
        : NetworkImage(pic);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          color: isBilibili ? scheme.surfaceContainer : Colors.black,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isBilibili && title.isNotEmpty)
                _titleBar(title, themed: true),
              // 缩略图 + 播放按钮
              if (_isLoaded)
                _buildPlayer(attrs)
              else
                GestureDetector(
                  onTap: _loadEmbed,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: image != null
                            ? Image(
                                image: image,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      color: isBilibili
                                          ? scheme.surfaceContainerHighest
                                          : Colors.black,
                                      child: Center(
                                        child: Icon(
                                          Symbols.video_library_rounded,
                                          size: 48,
                                          color: isBilibili
                                              ? scheme.onSurfaceVariant
                                              : Colors.white54,
                                        ),
                                      ),
                                    ),
                              )
                            : Center(
                                child: Icon(
                                  Symbols.video_library_rounded,
                                  size: 48,
                                  color: isBilibili
                                      ? scheme.onSurfaceVariant
                                      : Colors.white54,
                                ),
                              ),
                      ),
                      // 播放按钮
                      Container(
                        width: 60,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isBilibili
                              ? scheme.primary
                              : attrs.brandColor.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Symbols.play_arrow_rounded,
                          color: isBilibili ? scheme.onPrimary : Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              if (!isBilibili && title.isNotEmpty) _titleBar(title),
              if (description.isNotEmpty)
                Container(
                  color: theme.colorScheme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    description,
                    style: isBilibili
                        ? theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          )
                        : null,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(String title, {bool themed = false}) {
    final attrs = widget.videoAttrs;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final linked = attrs.url.isNotEmpty;
    return Material(
      color: themed
          ? scheme.surfaceContainer
          : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: InkWell(
        onTap: linked
            ? () => launchContentLink(
                context,
                attrs.url,
                preferInApp:
                    attrs.linkedVideo != null || attrs.provider == 'youtube',
              )
            : null,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: themed ? 12 : 8,
          ),
          child: Row(
            children: [
              if (themed) ...[
                Icon(
                  Symbols.ondemand_video_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: themed ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: themed
                      ? theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                        )
                      : theme.textTheme.bodyMedium?.copyWith(
                          color: linked ? scheme.primary : null,
                        ),
                ),
              ),
              if (widget.clickCount != null) ...[
                const SizedBox(width: 8),
                OneboxClickCount(count: widget.clickCount!),
              ],
              if (themed && linked) ...[
                const SizedBox(width: 8),
                Icon(
                  Symbols.open_in_new_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _cleanBilibiliTitle(String text) => text
      .replaceFirst(
        RegExp(
          r'[\s_]*[哔嗶]哩[哔嗶]哩(?:[_\s]+bilibili)?\s*$',
          caseSensitive: false,
        ),
        '',
      )
      .trim();

  static String _cleanBilibiliDescription(String text) {
    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where(
          (line) =>
              line.isNotEmpty &&
              !RegExp(
                r'^(?:https?://|<|视频简介[：:]?$|暂无简介[。.]?$|查看全部[。.]?$)',
                caseSensitive: false,
              ).hasMatch(line),
        );
    final result = lines.join(' ').replaceAll(RegExp(r'\s+'), ' ');
    return RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(result)
        ? result
        : '';
  }

  Widget _buildPlayer(_LazyVideoAttributes attrs) {
    final video = attrs.linkedVideo;
    if (!kIsWeb && video?.provider == 'bilibili') {
      return BilibiliVideoPlayer(
        key: ValueKey(video!.page),
        page: video.page,
        fallback: (page) => _buildIframe(
          attrs,
          url: oneboxVideoFor(page.toString())?.player.toString(),
        ),
      );
    }
    return _buildIframe(attrs);
  }

  /// 保留平台官方播放器作为回退。
  Widget _buildIframe(_LazyVideoAttributes attrs, {String? url}) {
    final embedUrl = url ?? attrs.embedUrl;
    if (embedUrl.isEmpty) return const SizedBox.shrink();

    // 复用 IframeWidget 渲染 WebView
    final iframeAttrs = IframeAttributes(
      src: embedUrl,
      allowFullscreen: true,
      allow: {
        'accelerometer',
        'autoplay',
        'encrypted-media',
        'gyroscope',
        'picture-in-picture',
      },
      title: attrs.title,
      classes: {'${attrs.provider}-onebox'},
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: IframeWidget(attributes: iframeAttrs, userInitiated: true),
        ),
      ),
    );
  }
}
