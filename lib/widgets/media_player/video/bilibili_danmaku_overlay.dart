import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:media_kit/media_kit.dart';

import '../../../services/media/bilibili_guest_features.dart';

/// 弹幕独立重绘，与播放进度一致，不参与视频控件的手势命中。
class BilibiliDanmakuOverlay extends StatefulWidget {
  const BilibiliDanmakuOverlay({
    super.key,
    required this.player,
    required this.entries,
  });

  final Player player;
  final List<BilibiliDanmaku> entries;

  @override
  State<BilibiliDanmakuOverlay> createState() => _BilibiliDanmakuOverlayState();
}

class _BilibiliDanmakuOverlayState extends State<BilibiliDanmakuOverlay>
    with SingleTickerProviderStateMixin {
  final _position = ValueNotifier<double>(0);
  final _clock = Stopwatch();
  late final Ticker _ticker;
  late final List<StreamSubscription<dynamic>> _listeners;
  late Duration _base;

  @override
  void initState() {
    super.initState();
    final stream = widget.player.stream;
    _ticker = createTicker((_) => _update());
    _listeners = [
      stream.position.listen((position) => _sync(position)),
      stream.playing.listen((_) => _sync(widget.player.state.position)),
      stream.buffering.listen((_) => _sync(widget.player.state.position)),
      stream.rate.listen((_) => _sync(widget.player.state.position)),
    ];
    _sync(widget.player.state.position);
  }

  void _sync(Duration position) {
    _base = position;
    final playback = widget.player.state;
    if (playback.playing && !playback.buffering) {
      _clock
        ..reset()
        ..start();
      if (!_ticker.isActive) _ticker.start();
    } else {
      _clock
        ..stop()
        ..reset();
      _ticker.stop();
    }
    _update();
  }

  void _update() {
    final elapsed = _clock.elapsedMicroseconds * widget.player.state.rate;
    _position.value =
        (_base.inMicroseconds + elapsed) / Duration.microsecondsPerSecond;
  }

  @override
  void dispose() {
    for (final listener in _listeners) {
      unawaited(listener.cancel());
    }
    _ticker.dispose();
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DanmakuPainter(
            widget.entries,
            _position,
            (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
              color: theme.brightness == Brightness.dark
                  ? colors.onSurface
                  : colors.onInverseSurface,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(color: colors.scrim, blurRadius: 3),
                Shadow(color: colors.scrim, blurRadius: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DanmakuPainter extends CustomPainter {
  _DanmakuPainter(this.entries, this.position, this.style)
    : super(repaint: position);

  final List<BilibiliDanmaku> entries;
  final ValueNotifier<double> position;
  final TextStyle style;
  static const _scrollLifetime = 8.0;
  static const _fixedLifetime = 4.0;

  int _lowerBound(double time) {
    var start = 0;
    var end = entries.length;
    while (start < end) {
      final mid = (start + end) ~/ 2;
      if (entries[mid].time < time) {
        start = mid + 1;
      } else {
        end = mid;
      }
    }
    return start;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final current = position.value;
    final rowHeight = (style.fontSize ?? 14) + 10;
    final rows = (size.height * 0.48 / rowHeight).floor().clamp(0, 7);
    if (rows < 2 || size.width <= 16) return;
    final fixedTop = List.filled(2, double.negativeInfinity);
    final fixedBottom = List.filled(2, double.negativeInfinity);
    final scrolling = List.filled(rows, double.negativeInfinity);
    final maxWidth = math.min(260.0, size.width * 0.68);
    final speed = (size.width + maxWidth) / _scrollLifetime;
    final start = _lowerBound(current - _scrollLifetime);
    final end = math.min(_lowerBound(current + 0.000001), start + 140);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var i = start; i < end; i++) {
      final item = entries[i];
      final age = current - item.time;
      final moving = item.mode == 1;
      if (age < 0 || age >= (moving ? _scrollLifetime : _fixedLifetime)) {
        continue;
      }
      final lanes = moving
          ? scrolling
          : item.mode == 5
          ? fixedTop
          : fixedBottom;
      final lane = lanes.indexWhere((until) => item.time >= until);
      if (lane < 0) continue;
      final painter = TextPainter(
        text: TextSpan(text: item.text, style: style),
        maxLines: 1,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);
      lanes[lane] =
          item.time + (moving ? (painter.width + 20) / speed : _fixedLifetime);
      final x = moving
          ? size.width - speed * age
          : (size.width - painter.width) / 2;
      final y = moving
          ? 8 + (lane + fixedTop.length) * rowHeight
          : item.mode == 5
          ? 8 + lane * rowHeight
          : size.height - (lane + 3) * rowHeight;
      if (x + painter.width >= 0) painter.paint(canvas, Offset(x, y));
      painter.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DanmakuPainter oldDelegate) =>
      oldDelegate.entries != entries || oldDelegate.style != style;
}
