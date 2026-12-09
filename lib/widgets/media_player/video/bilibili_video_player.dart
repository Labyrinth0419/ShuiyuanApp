import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../l10n/s.dart';
import '../../../providers/theme_provider.dart';
import '../../../services/dynamic_content_suspension_service.dart';
import '../../../services/media/bilibili_guest_features.dart';
import '../../../services/toast_service.dart';
import '../../../services/media/bilibili_playback.dart';
import '../../../services/navigation/app_route_observer.dart';
import '../../../services/network/bilibili_dns.dart';
import '../controls/playback_speed_menu.dart';
import 'bilibili_danmaku_overlay.dart';
import 'bilibili_desktop_controls.dart';
import 'bilibili_menu_button.dart';

final bilibiliPlaybackLoaderProvider = Provider((ref) => loadBilibiliPlayback);

/// 单独承载 B 站音画分轨，不改变站内视频的播放器会话。
class BilibiliVideoPlayer extends ConsumerStatefulWidget {
  const BilibiliVideoPlayer({
    super.key,
    required this.page,
    required this.fallback,
  });

  final Uri page;
  final Widget Function(Uri page) fallback;

  @override
  ConsumerState<BilibiliVideoPlayer> createState() =>
      _BilibiliVideoPlayerState();
}

class _BilibiliVideoPlayerState extends ConsumerState<BilibiliVideoPlayer>
    with RouteAware {
  static const _openTimeout = Duration(seconds: 12);
  final _cancel = CancelToken();
  final _quality = ValueNotifier<int?>(null);
  final _controlsRevision = ValueNotifier<int>(0);
  static const _danmakuKey = 'bilibili_danmaku_enabled';
  late Uri _partPage = widget.page;
  bool _danmakuEnabled = true;
  CancelToken? _extrasCancel;
  List<BilibiliDanmaku>? _danmaku;
  List<BilibiliSubtitle> _subtitles = const [];
  BilibiliSubtitle? _selectedSubtitle;
  SubtitleTrack? _subtitleTrack;
  Player? _player;
  VideoController? _controller;
  BilibiliPlayback? _source;
  BilibiliMediaRelay? _relay;
  bool _ready = false;
  bool _official = false;
  bool _switching = false;
  bool _fullscreen = false;
  bool _menuOpen = false;
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    DynamicContentSuspensionService.instance.addListener(_pauseIfCovered);
    unawaited(_start());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPushNext() {
    // 全屏路由先入栈，随后才通知播放器进入全屏；菜单也不应让视频暂停。
    if (_menuOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _fullscreen ||
          ModalRoute.of(context)?.isCurrent != false) {
        return;
      }
      _covered = true;
      _pauseIfCovered();
    });
  }

  @override
  void didPopNext() => _covered = false;

  bool get _suspended => DynamicContentSuspensionService.instance.suspended;

  void _pauseIfCovered() {
    final player = _player;
    if (player != null && player.state.playing && (_covered || _suspended)) {
      unawaited(player.pause());
    }
  }

  Future<void> _start() async {
    try {
      final load = ref.read(bilibiliPlaybackLoaderProvider);
      final source = await load(widget.page, _cancel);
      if (!mounted) return;
      if (source == null) {
        await _showOfficial();
        return;
      }
      final relay = await BilibiliDns.instance.openMediaRelay(
        referer: widget.page.toString(),
        userAgent: bilibiliPlaybackUserAgent,
      );
      if (!mounted) {
        relay.close();
        return;
      }
      _relay = relay;
      MediaKit.ensureInitialized();
      final player = _player = Player();
      final controller = _controller = VideoController(player);
      _source = source;
      _danmakuEnabled =
          ref.read(sharedPreferencesProvider).getBool(_danmakuKey) ?? true;
      _quality.value = source.initialQuality;
      setState(() {});
      await (() async {
        await player.open(
          _media(source, source.initialQuality),
          play: !_covered && !_suspended,
        );
        await Future.wait([
          controller.waitUntilFirstFrameRendered,
          _waitForAudio(player),
        ]);
      })().timeout(_openTimeout);
      if (mounted) {
        setState(() => _ready = true);
        _loadExtras(source);
      }
    } catch (_) {
      // 播放器异常可能含临时媒体地址，不能写进日志。
      if (mounted) await _showOfficial();
    }
  }

  Media _media(BilibiliPlayback source, int quality, {Duration? start}) =>
      Media(source.mediaUri(quality, route: _relay!.serve), start: start);

  void _loadExtras(BilibiliPlayback source) {
    _extrasCancel?.cancel();
    final cancel = _extrasCancel = CancelToken();
    _danmaku = null;
    _subtitles = const [];
    _controlsRevision.value++;
    unawaited(() async {
      final subtitles = await loadBilibiliSubtitles(
        _partPage,
        source.part.cid,
        cancel,
      );
      if (!mounted || cancel.isCancelled || subtitles.isEmpty) return;
      _subtitles = subtitles;
      _controlsRevision.value++;
    }());
    if (_danmakuEnabled) unawaited(_ensureDanmaku(source.part.cid, cancel));
  }

  Future<void> _ensureDanmaku(int cid, CancelToken cancel) async {
    if (_danmaku != null) return;
    _danmaku = const [];
    final entries = await loadBilibiliDanmaku(cid, cancel);
    if (!mounted || cancel.isCancelled) return;
    _danmaku = entries;
    _controlsRevision.value++;
  }

  void _toggleDanmaku() {
    _danmakuEnabled = !_danmakuEnabled;
    _controlsRevision.value++;
    unawaited(
      ref.read(sharedPreferencesProvider).setBool(_danmakuKey, _danmakuEnabled),
    );
    final cancel = _extrasCancel;
    if (_danmakuEnabled && cancel != null) {
      unawaited(_ensureDanmaku(_source!.part.cid, cancel));
    }
  }

  Future<void> _switchSubtitle(Player player, int index) async {
    if (index < 0) {
      await player.setSubtitleTrack(SubtitleTrack.no());
      if (!mounted || _player != player) return;
      _selectedSubtitle = null;
      _subtitleTrack = null;
    } else {
      final subtitle = _subtitles[index];
      final cancel = _extrasCancel!;
      final data = await loadBilibiliSubtitleText(subtitle, cancel);
      if (!mounted || cancel.isCancelled || _player != player) return;
      if (data == null) {
        ToastService.show(context.l10n.common_loadFailed);
        return;
      }
      final track = SubtitleTrack.data(data, title: subtitle.name);
      await player.setSubtitleTrack(track);
      if (!mounted || _player != player) return;
      _selectedSubtitle = subtitle;
      _subtitleTrack = track;
    }
    _controlsRevision.value++;
  }

  Future<void> _switchPart(int part, VideoState videoState) async {
    final player = _player;
    final previous = _source!;
    if (player == null || _switching || previous.part.number == part) return;
    _switching = true;
    final page = widget.page.replace(queryParameters: {'p': '$part'});
    try {
      final source = await ref.read(bilibiliPlaybackLoaderProvider)(
        page,
        _cancel,
      );
      if (!mounted || _player != player) return;
      _partPage = page;
      if (source == null) {
        await _showOfficial(videoState);
        return;
      }
      final preferred = _quality.value;
      final quality = source.qualities.contains(preferred)
          ? preferred!
          : source.initialQuality;
      _extrasCancel?.cancel();
      _danmaku = null;
      _subtitles = const [];
      _selectedSubtitle = null;
      _subtitleTrack = null;
      _controlsRevision.value++;
      await _openTracks(player, source, quality);
      if (!mounted || _player != player) return;
      _source = source;
      _quality.value = quality;
      _loadExtras(source);
    } catch (_) {
      if (mounted) await _showOfficial(videoState);
    } finally {
      _switching = false;
    }
  }

  Future<void> _openTracks(
    Player player,
    BilibiliPlayback source,
    int quality, {
    Duration? start,
  }) async {
    final playing = player.state.playing;
    await (() async {
      await player.open(_media(source, quality, start: start), play: playing);
      await Future.wait([
        if ((player.state.width ?? 0) <= 0)
          player.stream.width.firstWhere((width) => (width ?? 0) > 0),
        _waitForAudio(player),
      ]);
    })().timeout(_openTimeout);
  }

  Future<void> _switchQuality(int quality, VideoState videoState) async {
    final player = _player;
    if (player == null || _switching || quality == _quality.value) return;
    _switching = true;
    try {
      await _openTracks(
        player,
        _source!,
        quality,
        start: player.state.position,
      );
      if (!mounted || _player != player) return;
      if (_subtitleTrack case final track?) {
        await player.setSubtitleTrack(track);
      }
      if (mounted) _quality.value = quality;
    } catch (_) {
      if (mounted) await _showOfficial(videoState);
    } finally {
      _switching = false;
    }
  }

  Future<void> _waitForAudio(Player player) async {
    if ((player.state.audioParams.channelCount ?? 0) <= 0) {
      await player.stream.audioParams.firstWhere(
        (p) => (p.channelCount ?? 0) > 0,
      );
    }
  }

  Future<void> _showOfficial([VideoState? videoState]) async {
    if (videoState != null && videoState.mounted && videoState.isFullscreen()) {
      await videoState.exitFullscreen();
    }
    if (!mounted || _official) return;
    setState(() => _official = true);
    final player = _player;
    _player = null;
    _extrasCancel?.cancel();
    _relay?.close();
    if (player != null) unawaited(player.dispose());
  }

  @override
  void dispose() {
    DynamicContentSuspensionService.instance.removeListener(_pauseIfCovered);
    appRouteObserver.unsubscribe(this);
    _cancel.cancel();
    _extrasCancel?.cancel();
    _relay?.close();
    _quality.dispose();
    _controlsRevision.dispose();
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_official) return widget.fallback(_partPage);
    final controller = _controller;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (controller != null)
            IgnorePointer(
              ignoring: !_ready,
              child: Video(
                controller: controller,
                fill: Theme.of(context).colorScheme.surfaceContainerHighest,
                controls: _buildControls,
                onEnterFullscreen: () async {
                  _fullscreen = true;
                  await defaultEnterNativeFullscreen();
                },
                onExitFullscreen: () async {
                  _fullscreen = false;
                  await defaultExitNativeFullscreen();
                },
              ),
            ),
          if (!_ready)
            Center(
              child: CircularProgressIndicator(
                semanticsLabel: context.l10n.common_loading,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _select<T>(
    BuildContext anchor,
    Player player, {
    T? current,
    required List<PopupMenuEntry<T>> items,
    required Future<void> Function(T) apply,
  }) async {
    if (_menuOpen || _switching) return;
    _menuOpen = true;
    try {
      final selected = await BilibiliMenuButton.show<T>(
        anchor,
        current: current,
        items: items,
      );
      if (mounted && _player == player && selected != null) {
        await apply(selected);
      }
    } finally {
      _menuOpen = false;
    }
  }

  Widget _buildControls(VideoState videoState) => ValueListenableBuilder<int>(
    valueListenable: _controlsRevision,
    builder: (_, _, _) => LayoutBuilder(
      builder: (context, constraints) => _buildControlLayout(
        context,
        videoState,
        showTime: constraints.maxWidth >= 420,
      ),
    ),
  );

  Widget _buildControlLayout(
    BuildContext context,
    VideoState videoState, {
    required bool showTime,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = theme.brightness == Brightness.dark
        ? scheme.onSurface
        : scheme.onInverseSurface;
    final accent = theme.brightness == Brightness.dark
        ? scheme.primary
        : scheme.inversePrimary;
    final backdrop = theme.brightness == Brightness.dark
        ? scheme.surface
        : scheme.inverseSurface;
    Widget bufferingIndicator(BuildContext context) =>
        CircularProgressIndicator(
          color: accent,
          semanticsLabel: context.l10n.common_loading,
        );
    final player = videoState.widget.controller.player;
    final l10n = context.l10n;
    final speed = StreamBuilder<double>(
      stream: player.stream.rate,
      initialData: player.state.rate,
      builder: (_, snapshot) {
        final rate = snapshot.data ?? 1.0;
        return BilibiliMenuButton(
          tooltip: l10n.mediaPlayer_playbackSpeed,
          onOpen: (anchor) => _select<double>(
            anchor,
            player,
            current: rate,
            items: [
              for (final value in kPlaybackSpeedOptions)
                PopupMenuItem(
                  value: value,
                  child: Text(formatPlaybackSpeed(value)),
                ),
            ],
            apply: player.setRate,
          ),
          child: _menuLabel(formatPlaybackSpeed(rate), foreground),
        );
      },
    );
    final quality = ValueListenableBuilder<int?>(
      valueListenable: _quality,
      builder: (_, current, _) => BilibiliMenuButton(
        tooltip: l10n.mediaPlayer_videoQuality,
        onOpen: (anchor) => _select<int>(
          anchor,
          player,
          current: current,
          items: [
            for (final value in _source!.qualities)
              PopupMenuItem(value: value, child: Text(_qualityLabel(value))),
            PopupMenuItem(
              value: 0,
              child: Text(l10n.mediaPlayer_officialPlayer),
            ),
          ],
          apply: (value) => value == 0
              ? _showOfficial(videoState)
              : _switchQuality(value, videoState),
        ),
        child: _menuLabel(_qualityLabel(current ?? 0), foreground),
      ),
    );
    final volume = StreamBuilder<double>(
      stream: player.stream.volume,
      initialData: player.state.volume,
      builder: (_, snapshot) {
        final current = snapshot.data?.round() ?? 100;
        return BilibiliMenuButton(
          tooltip: l10n.mediaPlayer_volume,
          onOpen: (anchor) => _select<int>(
            anchor,
            player,
            current: current,
            items: [
              PopupMenuItem(value: 0, child: Text(l10n.mediaPlayer_mute)),
              for (final value in [25, 50, 75, 100])
                PopupMenuItem(value: value, child: Text('$value%')),
            ],
            apply: (value) => player.setVolume(value.toDouble()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              current == 0
                  ? Icons.volume_off_outlined
                  : Icons.volume_up_outlined,
              color: foreground,
              size: 20,
            ),
          ),
        );
      },
    );
    final danmaku = ValueListenableBuilder<int>(
      valueListenable: _controlsRevision,
      builder: (_, _, _) => Tooltip(
        message: _danmakuEnabled
            ? l10n.mediaPlayer_hideDanmaku
            : l10n.mediaPlayer_showDanmaku,
        child: Semantics(
          toggled: _danmakuEnabled,
          button: true,
          child: InkWell(
            onTap: _toggleDanmaku,
            child: showTime
                ? _menuLabel(
                    l10n.mediaPlayer_danmaku,
                    _danmakuEnabled ? accent : foreground,
                  )
                : Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: _danmakuEnabled ? accent : foreground,
                      size: 20,
                    ),
                  ),
          ),
        ),
      ),
    );
    final extras = ValueListenableBuilder<int>(
      valueListenable: _controlsRevision,
      builder: (context, _, _) =>
          _extraMenu(context, videoState, foreground) ??
          const SizedBox.shrink(),
    );
    // media_kit 的控制栏主题不会主动通知更换后的配置。
    final themeKey = ValueKey((foreground, accent, backdrop, showTime));
    final track = foreground.withValues(alpha: 0.25);
    final buffer = foreground.withValues(alpha: 0.52);
    final mobile =
        theme.platform == TargetPlatform.android ||
        theme.platform == TargetPlatform.iOS;
    if (mobile) {
      final data = kDefaultMaterialVideoControlsThemeData.copyWith(
        bottomButtonBar: [
          const MaterialPlayOrPauseButton(),
          if (showTime) const MaterialPositionIndicator(),
          danmaku,
          const Spacer(),
          speed,
          quality,
          volume,
          extras,
          const MaterialFullscreenButton(),
        ],
        buttonBarButtonSize: 22,
        buttonBarButtonColor: foreground,
        backdropColor: backdrop.withValues(alpha: 0.35),
        bufferingIndicatorBuilder: bufferingIndicator,
        seekBarPositionColor: accent,
        seekBarThumbColor: accent,
        seekBarColor: track,
        seekBarBufferColor: buffer,
      );
      return _withDanmaku(
        player,
        MaterialVideoControlsTheme(
          key: themeKey,
          normal: data,
          fullscreen: data,
          child: MaterialVideoControls(videoState),
        ),
      );
    }
    final data = kDefaultMaterialDesktopVideoControlsThemeData.copyWith(
      bottomButtonBar: [
        const MaterialDesktopPlayOrPauseButton(),
        if (showTime) const MaterialDesktopPositionIndicator(),
        danmaku,
        const Spacer(),
        speed,
        quality,
        volume,
        extras,
        const MaterialDesktopFullscreenButton(),
      ],
      buttonBarButtonSize: 22,
      buttonBarButtonColor: foreground,
      seekBarPositionColor: accent,
      seekBarThumbColor: accent,
      seekBarColor: track,
      seekBarHoverColor: track,
      seekBarBufferColor: buffer,
    );
    return _withDanmaku(
      player,
      MaterialDesktopVideoControlsTheme(
        key: themeKey,
        normal: data,
        fullscreen: data,
        child: BilibiliDesktopControls(
          video: videoState,
          backdropColor: backdrop.withValues(alpha: 0.38),
          bufferingIndicatorBuilder: bufferingIndicator,
        ),
      ),
    );
  }

  Widget _withDanmaku(Player player, Widget controls) => Stack(
    fit: StackFit.expand,
    children: [
      if (_danmaku case final entries?
          when _danmakuEnabled && entries.isNotEmpty)
        BilibiliDanmakuOverlay(
          key: ValueKey(_source?.part.cid),
          player: player,
          entries: entries,
        ),
      controls,
    ],
  );

  Widget? _extraMenu(BuildContext context, VideoState videoState, Color color) {
    final source = _source!;
    final showParts = source.parts.length > 1;
    final showSubtitles = _subtitles.isNotEmpty;
    if (!showParts && !showSubtitles) return null;
    final l10n = context.l10n;
    final player = videoState.widget.controller.player;
    return BilibiliMenuButton(
      tooltip: showParts && showSubtitles
          ? '${l10n.mediaPlayer_videoParts} / ${l10n.mediaPlayer_subtitles}'
          : showParts
          ? l10n.mediaPlayer_videoParts
          : l10n.mediaPlayer_subtitles,
      onOpen: (anchor) => _select<(bool, int)>(
        anchor,
        player,
        items: [
          if (showParts) ...[
            PopupMenuItem(
              enabled: false,
              child: Text(l10n.mediaPlayer_videoParts),
            ),
            for (final part in source.parts)
              CheckedPopupMenuItem(
                value: (true, part.number),
                checked: part.number == source.part.number,
                child: Text(
                  'P${part.number}${part.title.isEmpty ? '' : ' · ${part.title}'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          if (showParts && showSubtitles) const PopupMenuDivider(),
          if (showSubtitles) ...[
            PopupMenuItem(
              enabled: false,
              child: Text(l10n.mediaPlayer_subtitles),
            ),
            CheckedPopupMenuItem(
              value: (false, -1),
              checked: _selectedSubtitle == null,
              child: Text(l10n.mediaPlayer_hideSubtitles),
            ),
            for (final (index, subtitle) in _subtitles.indexed)
              CheckedPopupMenuItem(
                value: (false, index),
                checked: _selectedSubtitle == subtitle,
                child: Text(subtitle.name),
              ),
          ],
        ],
        apply: (choice) => choice.$1
            ? _switchPart(choice.$2, videoState)
            : _switchSubtitle(player, choice.$2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          showParts
              ? Icons.playlist_play_rounded
              : Icons.closed_caption_outlined,
          color: color,
          size: 20,
        ),
      ),
    );
  }

  Widget _menuLabel(String label, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    child: Text(label, style: TextStyle(color: color, fontSize: 12)),
  );

  String _qualityLabel(int quality) => switch (quality) {
    6 => '240p',
    16 => '360p',
    32 => '480p',
    64 => '720p',
    74 => '720p60',
    80 => '1080p',
    112 => '1080p+',
    116 => '1080p60',
    120 => '4K',
    125 => 'HDR',
    126 => 'Dolby Vision',
    127 => '8K',
    _ => '$quality',
  };
}
