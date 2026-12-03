import '../config/site_config.dart';

/// 从站点设置读取上传限制，缺失或无效时使用水源的默认值。
class UploadPolicy {
  const UploadPolicy(this.settings, {this.isStaff = false});

  final Map<String, dynamic>? settings;
  final bool isStaff;

  int get maxImageBytes =>
      _bytes(settings?['max_image_size_kb'], SiteConfig.defaultMaxImageBytes);

  int get maxAttachmentBytes => _bytes(
    settings?['max_attachment_size_kb'],
    SiteConfig.defaultMaxAttachmentBytes,
  );

  static int _bytes(dynamic raw, int fallback) {
    final value = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
    return value != null && value.isFinite && value > 0
        ? (value * 1024).floor()
        : fallback;
  }

  Set<String>? get allowedExtensions {
    final base = settings?['authorized_extensions'] as String?;
    if (base == null) return null;
    final staff = isStaff
        ? (settings?['authorized_extensions_for_staff'] as String?)
        : null;
    final values = [base, if (staff != null) staff]
        .join('|')
        .toLowerCase()
        .split('|')
        .map((ext) => ext.trim().replaceFirst(RegExp(r'^\.'), ''))
        .where((ext) => ext.isNotEmpty)
        .toSet();
    return values.contains('*') ? null : values;
  }

  /// AAC 的 m4a 与 mp4 使用相同容器；不再伪装成 xz 绕过扩展名白名单。
  String mediaFilename(String filePath) {
    final name = filePath.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    var ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    var result = name;
    final allowed = allowedExtensions;
    if (ext == 'm4a' &&
        allowed != null &&
        !allowed.contains(ext) &&
        allowed.contains('mp4')) {
      ext = 'mp4';
      result = '${name.substring(0, dot)}.mp4';
    }
    if (allowed != null && !allowed.contains(ext)) {
      throw FormatException('水源当前不支持 .$ext 上传，请转换为站点允许的格式。');
    }
    return result;
  }
}
