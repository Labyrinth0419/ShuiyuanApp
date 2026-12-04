import 'package:flutter/material.dart';

/// 顶部渐隐只取决于头部下缘和八像素过渡区，深滚时不再随每个位置更新重建。
class TopicListEdgeFade extends StatefulWidget {
  const TopicListEdgeFade({
    super.key,
    required this.header,
    required this.seamFor,
    required this.scrollController,
    required this.topInset,
  });

  final Listenable header;
  final double Function(double) seamFor;
  final ScrollController scrollController;
  final double topInset;

  @override
  State<TopicListEdgeFade> createState() => _TopicListEdgeFadeState();
}

class _TopicListEdgeFadeState extends State<TopicListEdgeFade> {
  late ({double seam, double cut}) _geometry;

  ({double seam, double cut}) _readGeometry() {
    final seam = widget.seamFor(widget.topInset);
    final positions = widget.scrollController.positions;
    final pixels = positions.length == 1 && positions.single.hasPixels
        ? positions.single.pixels
        : 0.0;
    final cut = ((pixels - (widget.topInset - seam)) / 8).clamp(0.0, 1.0);
    return cut <= 0.004 ? (seam: 0.0, cut: 0.0) : (seam: seam, cut: cut);
  }

  void _update() {
    final next = _readGeometry();
    if (next != _geometry) setState(() => _geometry = next);
  }

  @override
  void initState() {
    super.initState();
    widget.header.addListener(_update);
    widget.scrollController.addListener(_update);
    _geometry = _readGeometry();
  }

  @override
  void didUpdateWidget(TopicListEdgeFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.header != oldWidget.header) {
      oldWidget.header.removeListener(_update);
      widget.header.addListener(_update);
    }
    if (widget.scrollController != oldWidget.scrollController) {
      oldWidget.scrollController.removeListener(_update);
      widget.scrollController.addListener(_update);
    }
    _geometry = _readGeometry();
  }

  @override
  void dispose() {
    widget.header.removeListener(_update);
    widget.scrollController.removeListener(_update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).scaffoldBackgroundColor;
    final (:seam, :cut) = _geometry;
    if (cut == 0) return const SizedBox.shrink();
    return Positioned(
      top: seam,
      left: 0,
      right: 0,
      height: 24,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // 多停靠点近似 smoothstep（线性两点在梯度尾部有
              // 可感的"边"），整体强度随 cut
              colors: [
                color.withValues(alpha: cut),
                color.withValues(alpha: 0.85 * cut),
                color.withValues(alpha: 0.5 * cut),
                color.withValues(alpha: 0.15 * cut),
                color.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
