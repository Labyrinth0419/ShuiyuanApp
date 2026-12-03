import 'package:flutter/material.dart';
import 'package:jovial_svg/jovial_svg.dart';

/// 先让标志中的水滴落下，再从落点展开完整的水源标志。
class PreheatLogo extends StatefulWidget {
  const PreheatLogo({super.key, this.size = 108});

  final double size;

  @override
  State<PreheatLogo> createState() => _PreheatLogoState();
}

class _PreheatLogoState extends State<PreheatLogo>
    with TickerProviderStateMixin {
  late final _entry = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    _entry.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          !MediaQuery.disableAnimationsOf(context)) {
        _glow.repeat(reverse: true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entry.value = 1;
      _glow.stop();
    } else if (_entry.isDismissed) {
      _entry.forward();
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_entry, _glow]),
        child: RepaintBoundary(
          child: ScalableImageWidget.fromSISource(
            si: ScalableImageSource.fromSvg(
              DefaultAssetBundle.of(context),
              'assets/logo.svg',
            ),
          ),
        ),
        builder: (context, logo) {
          final fall = const Interval(
            0,
            0.32,
            curve: Curves.easeInOut,
          ).transform(_entry.value);
          final reveal = const Interval(
            0.32,
            1,
            curve: Curves.easeOutCubic,
          ).transform(_entry.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(
                    alpha: reveal * (0.12 + 0.10 * _glow.value),
                  ),
                  blurRadius: 36 + 16 * _glow.value,
                ),
              ],
            ),
            child: FractionalTranslation(
              translation: Offset(0, -0.15 * (1 - fall)),
              child: ClipPath(clipper: _WaterDropReveal(reveal), child: logo),
            ),
          );
        },
      ),
    );
  }
}

class _WaterDropReveal extends CustomClipper<Path> {
  const _WaterDropReveal(this.progress);
  final double progress;

  @override
  Path getClip(Size size) {
    if (progress == 1) return Path()..addRect(Offset.zero & size);
    // 坐标来自原图的 120×120 viewBox，只裁出左上深蓝色水滴，不另画一份图形。
    final unit = size.width / 120;
    return Path()
      ..addRect(Rect.fromLTRB(28 * unit, 23 * unit, 50 * unit, 52 * unit))
      ..addOval(
        Rect.fromCircle(
          center: Offset(38 * unit, 38 * unit),
          radius: progress * size.width,
        ),
      );
  }

  @override
  bool shouldReclip(_WaterDropReveal oldClipper) =>
      progress != oldClipper.progress;
}
