import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network/flux_request_spec.dart';

/// 网络层没有 WidgetRef，和设置页共用同一份已加载的偏好缓存。
enum ForumActivity {
  clicks('pref_forum_link_clicks'),
  online('pref_forum_online'),
  typing('pref_forum_typing');

  const ForumActivity(this.key);
  final String key;
  static SharedPreferences? _prefs;
  static void initialize(SharedPreferences prefs) => _prefs = prefs;
  bool get enabled => _prefs != null && read(_prefs!);
  static const requestKey = 'forumActivity';
  Map<String, dynamic> get requestOptions => {
    requestKey: this,
    FluxRequestKeys.skipRedirect: true,
    FluxRequestKeys.isSilent: true,
  };
  bool read(SharedPreferences prefs) => prefs.getBool(key) ?? true;
}

class ForumPresence {
  static DateTime? _lastActivity;
  static void touch() => _lastActivity = DateTime.now();
  static bool get foreground =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  static bool get online =>
      ForumActivity.online.enabled &&
      foreground &&
      _lastActivity != null &&
      DateTime.now().difference(_lastActivity!) < const Duration(minutes: 1);
}

/// 只用输入事件续报，打开编辑器和恢复草稿本身不代表正在输入。
class TypingReporter {
  TypingReporter(this.send, {required this.enabled});
  final void Function(bool present) send;
  final bool Function() enabled;
  DateTime? _lastSent;
  Timer? _idle;

  void changed(String text) {
    if (text.isEmpty || !enabled()) {
      stop();
      return;
    }
    final now = DateTime.now();
    if (_lastSent == null ||
        now.difference(_lastSent!) >= const Duration(seconds: 4)) {
      send(true);
      _lastSent = now;
    }
    _idle?.cancel();
    _idle = Timer(const Duration(seconds: 5), stop);
  }

  void stop() {
    _idle?.cancel();
    if (_lastSent != null && enabled()) send(false);
    _lastSent = null;
  }
}
