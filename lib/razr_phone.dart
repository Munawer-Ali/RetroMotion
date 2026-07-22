import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'razr_phone_painter.dart';

/// Interactive open RAZR V3. Buttons depress and give haptic feedback when
/// tapped; number / * / # keys type onto the on-screen display, the red end
/// key clears it. Pass [onKey] to react to any key press.
class RazrPhone extends StatefulWidget {
  final ValueChanged<String>? onKey;

  /// Optional widget rendered on the LCD (boot animation, home screen, etc.).
  /// When null, the LCD shows the dialed digits.
  final Widget? screen;

  const RazrPhone({super.key, this.onKey, this.screen});

  @override
  State<RazrPhone> createState() => _RazrPhoneState();
}

/// The LCD rectangle on the 108 x 300 grid, exposed so callers can align
/// screen content with the painted display.
const Rect kRazrLcdRect = Rect.fromLTRB(17, 28, 91, 140);

class _RazrPhoneState extends State<RazrPhone> {
  static const Size _base = Size(108, 300);
  String? _pressed;
  String _display = '';

  void _down(Offset local, Size size) {
    final key = _hit(local, size);
    if (key == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pressed = key;
      if (_isChar(key)) {
        _display += key;
        if (_display.length > 12) {
          _display = _display.substring(_display.length - 12);
        }
      } else if (key == 'end') {
        _display = '';
      }
    });
    widget.onKey?.call(key);
  }

  void _release() {
    if (_pressed != null) setState(() => _pressed = null);
  }

  bool _isChar(String k) => k.length == 1 && '0123456789*#'.contains(k);

  bool _inRect(double x, double y, double l, double t, double r, double b) =>
      x >= l && x <= r && y >= t && y <= b;

  String? _hit(Offset p, Size size) {
    final scale = math.min(size.width / _base.width, size.height / _base.height);
    final x = (p.dx - (size.width - _base.width * scale) / 2) / scale;
    final y = (p.dy - (size.height - _base.height * scale) / 2) / scale;

    // D-pad (centre 54,190 r15)
    final dx = x - 54, dy = y - 190;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist <= 15) {
      if (dist <= 7) return 'ok';
      if (dy.abs() >= dx.abs()) return dy < 0 ? 'up' : 'down';
      return dx < 0 ? 'left' : 'right';
    }
    // Send / end domes
    if ((x - 23) * (x - 23) + (y - 193) * (y - 193) <= 64) return 'send';
    if ((x - 85) * (x - 85) + (y - 193) * (y - 193) <= 64) return 'end';
    // Soft keys
    if (_inRect(x, y, 14, 166, 32, 182)) return 'soft_left';
    if (_inRect(x, y, 76, 166, 94, 182)) return 'soft_right';
    // Number pad
    if (_inRect(x, y, RazrPhonePainter.padL, RazrPhonePainter.padT,
        RazrPhonePainter.padR, RazrPhonePainter.padB)) {
      const cw = (RazrPhonePainter.padR - RazrPhonePainter.padL) / 3;
      const ch = (RazrPhonePainter.padB - RazrPhonePainter.padT) / 4;
      final col = ((x - RazrPhonePainter.padL) / cw).floor().clamp(0, 2);
      final row = ((y - RazrPhonePainter.padT) / ch).floor().clamp(0, 3);
      return RazrPhonePainter.labels[row][col];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _base.width / _base.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final scale =
              math.min(size.width / _base.width, size.height / _base.height);
          final tx = (size.width - _base.width * scale) / 2;
          final ty = (size.height - _base.height * scale) / 2;
          final lcd = Rect.fromLTRB(
            tx + kRazrLcdRect.left * scale,
            ty + kRazrLcdRect.top * scale,
            tx + kRazrLcdRect.right * scale,
            ty + kRazrLcdRect.bottom * scale,
          );

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _down(d.localPosition, size),
            onTapUp: (_) => Future.delayed(
                const Duration(milliseconds: 90), _release),
            onTapCancel: _release,
            child: Stack(
              children: [
                CustomPaint(
                  painter:
                      RazrPhonePainter(pressedKey: _pressed, display: _display),
                  size: Size.infinite,
                ),
                if (widget.screen != null)
                  Positioned.fromRect(
                    rect: lcd,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3 * scale),
                      child: widget.screen!,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
