import 'package:flutter/material.dart';

/// Draws the closed (folded) Motorola RAZR V3 front cover — external display,
/// camera with "VGA ZOOM 4X", and the batwing logo — with Canvas only.
///
/// Uses the same 108 x 300 grid as [RazrPhonePainter] and places the cover in
/// the lower region (y 150..290) so it lines up with the flip animation's hinge.
class ClosedRazrPainter extends CustomPainter {
  const ClosedRazrPainter();

  static const double _baseW = 108;
  static const double _baseH = 300;

  static const _edge = Color(0xFF868C92);
  static const _hi = Color.fromARGB(191, 242, 244, 245);
  static const _silver = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF9BA1A7), Color(0xFFEEF1F3), Color(0xFFCDD2D6),
      Color(0xFFEEF1F3), Color(0xFF9BA1A7),
    ],
    stops: [0.0, 0.16, 0.5, 0.84, 1.0],
  );
  static const _extScreen = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF20262E), Color(0xFF0C1016)],
  );

  @override
  void paint(Canvas c, Size size) {
    final scale = (size.width / _baseW).clamp(0.0, size.height / _baseH);
    c.save();
    c.translate((size.width - _baseW * scale) / 2,
        (size.height - _baseH * scale) / 2);
    c.scale(scale);

    Paint fill(Color col) => Paint()..color = col..isAntiAlias = true;
    Paint stroke(Color col, [double w = 1]) => Paint()
      ..color = col..style = PaintingStyle.stroke..strokeWidth = w
      ..isAntiAlias = true;
    RRect rr(double l, double t, double r, double b, double rad) =>
        RRect.fromLTRBR(l, t, r, b, Radius.circular(rad));
    Rect rc(double l, double t, double r, double b) => Rect.fromLTRB(l, t, r, b);

    // body
    final body = rr(8, 150, 100, 290, 11);
    c.drawRRect(body.shift(const Offset(0, 3)),
        Paint()..color = const Color(0x37000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    c.drawRRect(body,
        Paint()..shader = _silver.createShader(body.outerRect)..isAntiAlias = true);
    c.drawRRect(body, stroke(_edge, 1));
    c.drawLine(const Offset(12, 156), const Offset(12, 286), stroke(_hi, 1));

    // camera lens + VGA text
    c.drawOval(rc(57, 160, 67, 170),
        Paint()..color = const Color(0xFF3B3F44)..isAntiAlias = true);
    c.drawOval(rc(57, 160, 67, 170), stroke(const Color(0xFF20242A), 1));
    c.drawOval(rc(59.5, 162.5, 64.5, 167.5), fill(const Color(0xFF15181C)));
    c.drawOval(rc(60.5, 163.5, 62.5, 165.5), fill(const Color(0xFF4A4E52)));
    _text(c, 'VGA ZOOM 4X', 70, 165, 3.2, const Color(0xFF6B7176));

    // external display
    final ext = rr(40, 178, 72, 206, 3);
    c.drawRRect(ext,
        Paint()..shader = _extScreen.createShader(ext.outerRect)..isAntiAlias = true);
    c.drawRRect(ext, stroke(const Color(0xFF5C6167), 1));
    c.save();
    c.clipRRect(ext);
    c.drawPath(
      Path()..moveTo(40, 178)..lineTo(52, 178)..lineTo(44, 206)..lineTo(40, 206)..close(),
      fill(const Color(0x28FFFFFF)),
    );
    c.restore();

    // batwing logo (circle + stylised M)
    const lx = 54.0, ly = 234.0, lr = 9.0;
    c.drawCircle(const Offset(lx, ly), lr, stroke(const Color(0xFF7B8188), 1.2));
    final m = stroke(const Color(0xFF5A5F64), 1.4)..strokeJoin = StrokeJoin.round;
    c.drawPath(
      Path()
        ..moveTo(lx - 5, ly + 4)..lineTo(lx - 5, ly - 2)
        ..lineTo(lx, ly + 3)..lineTo(lx + 5, ly - 2)..lineTo(lx + 5, ly + 4),
      m,
    );

    // mic + hinge seam
    c.drawOval(rc(53, 251, 55, 253), fill(const Color(0xFF7C8288)));
    c.drawLine(const Offset(18, 274), const Offset(90, 274),
        stroke(const Color(0x26000000), 0.8));
    c.drawLine(const Offset(18, 275), const Offset(90, 275), stroke(const Color(0x66FFFFFF), 0.6));

    c.restore();
  }

  void _text(Canvas c, String s, double cx, double cy, double size, Color col) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              color: col, fontSize: size, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant ClosedRazrPainter oldDelegate) => false;
}
