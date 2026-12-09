import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// 保留 media_kit 的桌面按钮和进度条，自绘其未开放配色的遮罩。
class BilibiliDesktopControls extends StatefulWidget {
  const BilibiliDesktopControls({
    super.key,
    required this.video,
    required this.backdropColor,
    required this.bufferingIndicatorBuilder,
  });

  final VideoState video;
  final Color backdropColor;
  final WidgetBuilder bufferingIndicatorBuilder;

  @override
  State<BilibiliDesktopControls> createState() =>
      _BilibiliDesktopControlsState();
}

class _BilibiliDesktopControlsState extends State<BilibiliDesktopControls> {
  Timer? _hideTimer;
  bool _visible = false;
  bool _seeking = false;
  bool _hovering = false;

  void _setVisible(bool visible) {
    if (_visible == visible) return;
    setState(() => _visible = visible);
    final settings = MaterialDesktopVideoControlsTheme.of(context).normal;
    final video = widget.video;
    video.setSubtitleViewPadding(
      video.widget.subtitleViewConfiguration.padding +
          EdgeInsets.only(bottom: visible ? settings.buttonBarHeight : 0),
    );
  }

  void _restartTimer(Duration timeout) {
    _hideTimer?.cancel();
    if (_seeking) return;
    _hideTimer = Timer(timeout, () => _setVisible(false));
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = MaterialDesktopVideoControlsTheme.of(context).normal;
    final player = widget.video.widget.controller.player;
    final duration = settings.controlsTransitionDuration;
    final padding = isFullscreen(context)
        ? MediaQuery.paddingOf(context)
        : EdgeInsets.zero;

    void reveal(PointerEvent _) {
      _hovering = true;
      _setVisible(true);
      _restartTimer(settings.controlsHoverDuration);
    }

    void seekBy(int seconds) => unawaited(
      player.seek(player.state.position + Duration(seconds: seconds)),
    );

    void changeVolume(double amount) => unawaited(
      player.setVolume((player.state.volume + amount).clamp(0, 100)),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): player.playOrPause,
        const SingleActivator(LogicalKeyboardKey.mediaPlayPause):
            player.playOrPause,
        const SingleActivator(LogicalKeyboardKey.mediaPlay): player.play,
        const SingleActivator(LogicalKeyboardKey.mediaPause): player.pause,
        const SingleActivator(LogicalKeyboardKey.mediaTrackNext): player.next,
        const SingleActivator(LogicalKeyboardKey.mediaTrackPrevious):
            player.previous,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => seekBy(-2),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => seekBy(2),
        const SingleActivator(LogicalKeyboardKey.keyJ): () => seekBy(-10),
        const SingleActivator(LogicalKeyboardKey.keyI): () => seekBy(10),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            changeVolume(5),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            changeVolume(-5),
        const SingleActivator(LogicalKeyboardKey.keyF):
            widget.video.toggleFullscreen,
        const SingleActivator(LogicalKeyboardKey.escape):
            widget.video.exitFullscreen,
      },
      child: Focus(
        autofocus: true,
        child: MouseRegion(
          onEnter: reveal,
          onHover: reveal,
          onExit: (_) {
            _hovering = false;
            _hideTimer?.cancel();
            if (!_seeking) _setVisible(false);
          },
          child: Listener(
            onPointerCancel: (_) {
              if (_seeking) _finishSeek();
            },
            onPointerSignal: (event) {
              if (event is PointerScrollEvent && event.scrollDelta.dy != 0) {
                changeVolume(event.scrollDelta.dy < 0 ? 5 : -5);
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onDoubleTap: widget.video.toggleFullscreen,
                  onVerticalDragUpdate: (details) {
                    final delta = details.delta.dy;
                    if (delta != 0) changeVolume(delta < 0 ? 5 : -5);
                  },
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _visible ? 1 : 0,
                    duration: duration,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.5, 1],
                          colors: [
                            widget.backdropColor.withValues(alpha: 0),
                            widget.backdropColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedSwitcher(
                    duration: duration,
                    child: _visible
                        ? Padding(
                            padding: padding,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.translate(
                                  offset: const Offset(0, 16),
                                  child: MaterialDesktopSeekBar(
                                    onSeekStart: () {
                                      _seeking = true;
                                      _hideTimer?.cancel();
                                    },
                                    onSeekEnd: _finishSeek,
                                  ),
                                ),
                                Padding(
                                  padding: settings.bottomButtonBarMargin,
                                  child: Material(
                                    type: MaterialType.transparency,
                                    child: SizedBox(
                                      height: settings.buttonBarHeight,
                                      child: Row(
                                        children: settings.bottomButtonBar,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                IgnorePointer(
                  child: Center(
                    child: StreamBuilder<bool>(
                      stream: player.stream.buffering,
                      initialData: player.state.buffering,
                      builder: (context, snapshot) => AnimatedSwitcher(
                        duration: duration,
                        child: snapshot.data == true
                            ? widget.bufferingIndicatorBuilder(context)
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _finishSeek() {
    _seeking = false;
    if (_hovering) {
      final settings = MaterialDesktopVideoControlsTheme.of(context).normal;
      _restartTimer(settings.controlsHoverDuration);
    } else {
      _setVisible(false);
    }
  }
}
