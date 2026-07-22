import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

/// Short Motorola-style power-on animation shown on the LCD once the phone
/// opens: the batwing logo glows in, the "MOTOROLA" wordmark fades up, a chime
/// plays, then [onDone] fires so the host can show the home screen.
class BootScreen extends StatefulWidget {
  final VoidCallback? onDone;
  const BootScreen({super.key, this.onDone});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _player.play(AssetSource('boot_chime.wav'), volume: 0.9);
    _c.forward().whenComplete(() => widget.onDone?.call());
  }

  @override
  void dispose() {
    _c.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        painter: _BootPainter(_c.value),
        size: Size.infinite,
      ),
    );
  }
}

class _BootPainter extends CustomPainter {
  final double t;
  const _BootPainter(this.t);

  double _seg(double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    c.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF000000));

    final logoIn = Curves.easeOutBack.transform(_seg(0.05, 0.45));
    final textIn = _seg(0.35, 0.7);
    final fade = 1 - _seg(0.9, 1.0); // gentle fade at the end

    final cx = w / 2, cy = h * 0.42;
    final r = (h * 0.16) * (0.6 + 0.4 * logoIn);

    // soft glow
    c.drawCircle(
      Offset(cx, cy),
      r * 1.7,
      Paint()
        ..color = Color.fromRGBO(90, 150, 255, 0.20 * logoIn * fade)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6),
    );

    final blue = Color.fromRGBO(150, 190, 255, logoIn * fade);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.12
      ..color = blue
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    c.drawCircle(Offset(cx, cy), r, ring);
    // stylised batwing "M"
    final m = Path()
      ..moveTo(cx - r * 0.55, cy + r * 0.42)
      ..lineTo(cx - r * 0.55, cy - r * 0.25)
      ..lineTo(cx, cy + r * 0.32)
      ..lineTo(cx + r * 0.55, cy - r * 0.25)
      ..lineTo(cx + r * 0.55, cy + r * 0.42);
    c.drawPath(m, ring);

    // wordmark
    if (textIn > 0) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'MOTOROLA',
          style: TextStyle(
            color: Color.fromRGBO(220, 234, 255, textIn * fade),
            fontSize: h * 0.075,
            fontWeight: FontWeight.w700,
            letterSpacing: h * 0.012,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, Offset(cx - tp.width / 2, cy + r * 1.2));
    }
  }

  @override
  bool shouldRepaint(covariant _BootPainter old) => old.t != t;
}
