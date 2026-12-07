import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// 每次只展开一个可见名单；被回收的楼层不会占用队列中的延时。
class _ExpansionQueue {
  static final _waiting = <VoidCallback, int>{};
  static Timer? _timer;

  static void add(VoidCallback callback, int delay) {
    _waiting.putIfAbsent(callback, () => delay);
    _schedule();
  }

  static void remove(VoidCallback callback) {
    if (_waiting.keys.firstOrNull != callback) {
      _waiting.remove(callback);
      return;
    }
    _timer?.cancel();
    _timer = null;
    _waiting.remove(callback);
    _schedule();
  }

  static void _schedule() {
    if (_timer != null || _waiting.isEmpty) return;
    final first = _waiting.entries.first;
    _timer = Timer(Duration(milliseconds: first.value), () {
      _timer = null;
      _waiting.remove(first.key);
      first.key();
      _schedule();
    });
  }
}

class LikeUsersDisclosure extends StatefulWidget {
  const LikeUsersDisclosure({
    required super.key,
    required this.autoDelayMs,
    required this.builder,
  });
  final int? autoDelayMs;
  final Widget Function(bool expanded, VoidCallback toggle) builder;
  @override
  State<LikeUsersDisclosure> createState() => _LikeUsersDisclosureState();
}

class _LikeUsersDisclosureState extends State<LikeUsersDisclosure> {
  final _detectorKey = UniqueKey();
  bool _visible = false, _auto = false;
  bool? _manual;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _manual =
        PageStorage.maybeOf(context)?.readState(context, identifier: widget.key)
            as bool? ??
        _manual;
  }

  @override
  void didUpdateWidget(LikeUsersDisclosure old) {
    super.didUpdateWidget(old);
    if (old.autoDelayMs != widget.autoDelayMs) {
      _ExpansionQueue.remove(_open);
      if (widget.autoDelayMs == null) {
        _auto = false;
        _visible = false;
      }
      _schedule();
    }
  }

  void _open() {
    if (mounted && _visible && _manual == null && widget.autoDelayMs != null) {
      setState(() => _auto = true);
    }
  }

  void _schedule() {
    final delay = widget.autoDelayMs;
    if (_visible && delay != null && !_auto && _manual == null) {
      _ExpansionQueue.add(_open, delay);
    } else {
      _ExpansionQueue.remove(_open);
    }
  }

  void _toggle() {
    setState(() => _manual = !(_manual ?? _auto));
    PageStorage.maybeOf(
      context,
    )?.writeState(context, _manual, identifier: widget.key);
    _schedule();
  }

  @override
  void dispose() {
    _ExpansionQueue.remove(_open);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.builder(_manual ?? _auto, _toggle);
    if (widget.autoDelayMs == null) return child;
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: (info) {
        if (!mounted) return;
        _visible = info.visibleFraction > 0;
        _schedule();
      },
      child: child,
    );
  }
}
