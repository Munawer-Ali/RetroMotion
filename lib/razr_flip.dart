import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'razr_phone.dart';
import 'razr_phone_painter.dart';
import 'razr_closed_painter.dart';
import 'boot_screen.dart';
import 'razr_os.dart';

/// A closed RAZR that flips open with a 3D clamshell animation when tapped,
/// revealing the fully interactive [RazrPhone]. Long-press to fold it closed.
///
/// The lid pivots about the hinge line: the outer cover shows during the first
/// half of the swing, the inner screen during the second half — exactly like a
/// real clamshell passing through vertical.
class RazrFlip extends StatefulWidget {
  const RazrFlip({super.key});

  @override
  State<RazrFlip> createState() => _RazrFlipState();
}

class _RazrFlipState extends State<RazrFlip>
    with SingleTickerProviderStateMixin {
  static const double _hingeY = 154; // on the 108 x 300 grid
  static const double _coverCenterY = 220;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        setState(() {
          _opened = true;
          _bootDone = false; // play the boot animation each time it opens
        });
      }
      if (s == AnimationStatus.dismissed) setState(() => _opened = false);
    });

  bool _opened = false;
  bool _bootDone = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _open() {
    if (_c.isAnimating) return;
    HapticFeedback.mediumImpact();
    _c.forward();
  }

  void _close() {
    setState(() => _opened = false);
    HapticFeedback.mediumImpact();
    _c.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 100 / 300,
      child: LayoutBuilder(
        builder: (context, con) {
          if (_opened) {
            return GestureDetector(
              onLongPress: _close,
              child: _bootDone
                  ? const PhoneOS()
                  : RazrPhone(
                      screen: BootScreen(
                        onDone: () {
                          if (mounted) setState(() => _bootDone = true);
                        },
                      ),
                    ),
            );
          }

          final w = con.maxWidth, h = con.maxHeight;
          final scale = math.min(w / 108, h / 300);
          final origin = Offset(w / 2, (h - 300 * scale) / 2 + _hingeY * scale);

          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final coverAngle = -(math.pi / 2) * (t / 0.5).clamp(0.0, 1.0);
              final topAngle =
                  (math.pi / 2) * (1 - ((t - 0.5) / 0.5).clamp(0.0, 1.0));
              final shift = -(1 - t) * (_coverCenterY - 150) * scale;

              Matrix4 flip(double a) => Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateX(a);

              final layers = <Widget>[
                const Positioned.fill(
                  child: CustomPaint(
                      painter: RazrPhonePainter(part: RazrPart.body)),
                ),
              ];
              if (t >= 0.5) {
                layers.add(Positioned.fill(
                  child: Transform(
                    origin: origin,
                    transform: flip(topAngle),
                    child: const CustomPaint(
                        painter: RazrPhonePainter(part: RazrPart.top)),
                  ),
                ));
              }
              if (t < 0.5) {
                layers.add(Positioned.fill(
                  child: Transform(
                    origin: origin,
                    transform: flip(coverAngle),
                    child: const CustomPaint(painter: ClosedRazrPainter()),
                  ),
                ));
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: t == 0 ? _open : null,
                child: Transform.translate(
                  offset: Offset(0, shift),
                  child: Stack(children: layers),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
