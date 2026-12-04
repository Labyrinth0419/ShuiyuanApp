import 'preloaded_data_service.dart';
import '../utils/url_helper.dart';
import '../utils/emoji_shortcodes.dart';
import '../utils/noto_emoji.dart';

/// Emoji URL 解析器
///
/// 与 Discourse 官方逻辑一致：
/// - 自定义 emoji（如 bili_114）：从预加载数据 `customEmoji` 注册，URL 由服务端提供
/// - 标准 emoji（如 heart、smile）：URL 确定性拼接 `/images/emoji/noto/{name}.png?v=16`
/// - 不依赖 `/emojis.json` API（该接口仅供 emoji picker 使用）
class EmojiHandler {
  static final EmojiHandler _instance = EmojiHandler._internal();
  factory EmojiHandler() => _instance;
  EmojiHandler._internal();

  List<Map<String, dynamic>>? _source;
  Map<String, String> _customEmojiMap = {};

  /// 预加载数据可能在登录后才到；只在水源更换目录时重建索引。
  void init() {
    final entries = PreloadedDataService().customEmoji;
    if (identical(entries, _source)) return;
    _source = entries;
    _customEmojiMap = {
      for (final entry in entries ?? const [])
        if (entry['name'] is String && entry['url'] is String)
          entry['name'] as String: entry['url'] as String,
    };
  }

  /// 将文本中的 :emoji: 替换为 HTML img 标签
  String replaceEmojis(String text) {
    return text.replaceAllMapped(emojiShortcodeRegex, (match) {
      final name = normalizeEmojiShortcodeName(match.group(1)!);
      final fullUrl = getEmojiUrl(name);
      return '<img src="$fullUrl" alt=":$name:" class="emoji" title=":$name:">';
    });
  }

  /// 获取 emoji 的完整 URL
  ///
  /// 优先查找自定义 emoji（有服务端提供的真实 URL），
  /// 未找到则使用标准 emoji 的确定性路径。
  String getEmojiUrl(String name) {
    final normalized = normalizeEmojiShortcodeName(name);

    // 优先查自定义 emoji（如 bili_114、tsai 等）
    init();
    final customUrl = _customEmojiMap[normalized];
    if (customUrl != null) {
      return UrlHelper.resolveUrlWithCdn(customUrl);
    }

    return UrlHelper.resolveUrlWithCdn(NotoEmoji.sitePath(normalized));
  }
}
