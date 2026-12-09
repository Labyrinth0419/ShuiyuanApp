import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../plugins/local_script.dart';
import '../plugins/plugin_manifest.dart';
import 'discourse_providers.dart';
import 'theme_provider.dart';

typedef PostSignatureSettings = ({bool enabled, String markdown});

final postSignatureStoreProvider = Provider<PostSignatureStore>(
  (ref) => PostSignatureStore(ref.watch(sharedPreferencesProvider)),
);

/// 签名会成为公开正文的一部分，不能在设备上不同账号间自动继承。
class PostSignatureStore {
  const PostSignatureStore(this._prefs);

  final SharedPreferences _prefs;
  static const maxLength = 500;

  String _key(int userId) => 'post_signature_$userId';

  PostSignatureSettings read(int userId) {
    final value = _prefs.getStringList(_key(userId));
    if (value == null || value.length != 2) {
      return (enabled: false, markdown: '');
    }
    return (enabled: value[0] == '1', markdown: value[1]);
  }

  Future<void> save(int userId, PostSignatureSettings settings) async {
    final text = settings.markdown.trim();
    final enabled = settings.enabled && text.isNotEmpty;
    await _prefs.setStringList(_key(userId), [enabled ? '1' : '0', text]);
  }

  String append(int? userId, String body) {
    if (userId == null || body.trim().isEmpty) return body;
    final settings = read(userId);
    if (!settings.enabled || settings.markdown.isEmpty) return body;
    final suffix = '\n\n---\n\n${settings.markdown}';
    final trimmed = body.trimRight();
    return trimmed.endsWith(suffix) ? body : '$trimmed$suffix';
  }
}

String publicPostWithSignature(WidgetRef ref, String body) {
  if (LocalScript.active(PluginHook.postSignature).isEmpty) return body;
  return ref
      .read(postSignatureStoreProvider)
      .append(ref.read(currentUserProvider).value?.id, body);
}
