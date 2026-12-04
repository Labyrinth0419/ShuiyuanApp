import 'dart:async';

/// 一次话题阅读会话。只累计连续两次采样都在视口内的楼层，不推断中间楼层。
class TopicReadingSession {
  TopicReadingSession({
    required this.account,
    required this.visible,
    required this.send,
    required this.onRead,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final int? Function() account;
  final Set<int> Function() visible;
  final Future<bool> Function(int milliseconds, Map<int, int> floors) send;
  final void Function(Set<int> floors) onRead;
  final DateTime Function() _now;
  Timer? _timer;
  int? _owner;
  Set<int> _previous = {};
  Map<int, int> _pending = {};
  int _time = 0;
  late DateTime _lastTick, _lastActivity, _lastFlush;
  Future<void>? _sending;
  bool _flushAfterSend = false;
  bool _abandoned = false;

  void start() {
    if (_abandoned) return;
    final id = account();
    if (_timer != null && id == _owner) return;
    _timer?.cancel();
    _timer = null;
    if (id == null) {
      _clear();
      return;
    }
    if (_owner != id) _clear();
    _owner = id;
    _lastTick = _lastActivity = _now();
    _lastFlush = _lastTick.subtract(const Duration(seconds: 15));
    _previous = visible();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void scrolled() {
    if (_timer != null) _lastActivity = _now();
  }

  void _tick() {
    if (_owner != account()) {
      _timer?.cancel();
      _timer = null;
      _clear();
      return;
    }
    final now = _now();
    final current = visible();
    final ms = now.difference(_lastTick).inMilliseconds.clamp(0, 1000);
    if (ms > 0 && now.difference(_lastActivity) < const Duration(minutes: 3)) {
      final read = current.intersection(_previous);
      if (read.isNotEmpty) {
        _time += ms;
        for (final floor in read) {
          _pending[floor] = (_pending[floor] ?? 0) + ms;
        }
      }
    }
    _previous = current;
    _lastTick = now;
    if (_time > 0 &&
        now.difference(_lastFlush) >= const Duration(seconds: 15)) {
      _lastFlush = now;
      _flush();
    }
  }

  void pause() {
    if (_timer == null) return;
    _tick();
    _timer?.cancel();
    _timer = null;
    _flush();
  }

  void _clear() {
    _time = 0;
    _pending = {};
    _previous = {};
    _flushAfterSend = false;
  }

  void _flush() {
    if (_time == 0 || _owner != account() || _abandoned) return;
    if (_sending != null) {
      _flushAfterSend = true;
      return;
    }
    final floors = _pending;
    final ms = _time;
    final owner = _owner;
    _pending = {};
    _time = 0;
    _sending = send(ms, floors)
        .then((ok) {
          if (_abandoned || account() != owner || _owner != owner) return;
          if (ok) {
            onRead(floors.keys.toSet());
          } else if (_timer != null) {
            // 暂时断网时留到下个批次，不在后台重试。
            _time += ms;
            floors.forEach((k, v) => _pending[k] = (_pending[k] ?? 0) + v);
          }
        })
        .whenComplete(() {
          _sending = null;
          if (_flushAfterSend) {
            _flushAfterSend = false;
            _flush();
          }
        });
  }

  /// 标记未读必须在最后一个已发请求完成后再回退服务端游标。
  Future<void> abandon() async {
    _abandoned = true;
    _timer?.cancel();
    _timer = null;
    _clear();
    await _sending;
  }

  void enable() => _abandoned = false;
}
