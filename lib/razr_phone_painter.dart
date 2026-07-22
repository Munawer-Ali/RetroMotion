import 'package:flutter/material.dart';

/// Which portion of the phone to paint (used by the flip animation).
enum RazrPart { all, top, body }

/// Draws the open Motorola RAZR V3 using only the Canvas API — matched to the
/// real device: tall narrow body, corner soft keys, green send / orange end
/// keys flanking a 4-way D-pad, and a flat etched number pad.
///
/// Laid out on a fixed 108 x 300 grid, then scaled to fit any size.
class RazrPhonePainter extends CustomPainter {
  /// Key currently held down (e.g. '5', 'send', 'up') — drawn pressed.
  final String? pressedKey;

  /// Text shown on the LCD, as if dialing.
  final String display;

  /// Which portion to paint. [RazrPart.all] draws the whole open phone.
  final RazrPart part;

  const RazrPhonePainter({
    this.pressedKey,
    this.display = '',
    this.part = RazrPart.all,
  });

  static const double _baseW = 108;
  static const double _baseH = 300;

  // Number-pad geometry shared by the painter and hit-testing.
  static const double padL = 13, padT = 208, padR = 95, padB = 290;
  static const labels = [
    ['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['*', '0', '#'],
  ];

  static const _edge = Color(0xFF868C92);
  static const _ink = Color(0xFF34383C);
  static const _sub = Color(0xFF6B7176);
  static const _arrow = Color(0xFF54595E);
  static const _hi = Color(0xFFF2F4F5);

  static const _silver = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF9BA1A7), Color(0xFFEEF1F3), Color(0xFFCDD2D6),
      Color(0xFFEEF1F3), Color(0xFF9BA1A7),
    ],
    stops: [0.0, 0.16, 0.5, 0.84, 1.0],
  );
  static const _plate = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFFE6E9EC), Color(0xFFD3D8DC), Color(0xFFC0C5CA)],
    stops: [0.0, 0.5, 1.0],
  );
  static const _glass = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF2A2F37), Color(0xFF0E121A), Color(0xFF05070B)],
    stops: [0.0, 0.5, 1.0],
  );
  static const _lcd = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0A0A), Color(0xFF000000)],
  );
  static const _keyMetal = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFFE8ECEF), Color(0xFFC6CBD0)],
  );
  static const _dome = Alignment(-0.3, -0.36);
  static const _dpadDome = RadialGradient(
    center: _dome, radius: 0.95,
    colors: [Color(0xFFEBEEF1), Color(0xFFC6CBD0), Color(0xFFA4A9AE)],
    stops: [0.0, 0.6, 1.0],
  );
  static const _greenDome = RadialGradient(
    center: _dome, radius: 1.0,
    colors: [Color(0xFF67C578), Color(0xFF2E9E43), Color(0xFF1B7030)],
    stops: [0.0, 0.55, 1.0],
  );
  static const _orangeDome = RadialGradient(
    center: _dome, radius: 1.0,
    colors: [Color(0xFFE68A5E), Color(0xFFD2521F), Color(0xFF9B3A12)],
    stops: [0.0, 0.55, 1.0],
  );
  static const _okDome = RadialGradient(
    center: _dome, radius: 1.0,
    colors: [Color(0xFFDCE7E0), Color(0xFFAEC6B5)],
  );
  static const _hingeGrad = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [
      Color(0xFFA7ACB2), Color(0xFFEAEDF0), Color(0xFFF5F7F8),
      Color(0xFFD2D7DB), Color(0xFF999FA5),
    ],
    stops: [0.0, 0.28, 0.5, 0.66, 1.0],
  );
  static const _capDome = RadialGradient(
    center: _dome, radius: 0.95,
    colors: [Color(0xFFEDF0F2), Color(0xFFC4C9CE), Color(0xFF9BA1A7)],
    stops: [0.0, 0.6, 1.0],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / _baseW).clamp(0.0, size.height / _baseH);
    canvas.save();
    canvas.translate((size.width - _baseW * scale) / 2,
        (size.height - _baseH * scale) / 2);
    canvas.scale(scale);

    if (part == RazrPart.all || part == RazrPart.top) _top(canvas);
    if (part == RazrPart.all || part == RazrPart.body) {
      _bottom(canvas);
      _hinge(canvas); // drawn last so the barrel sits in front of both halves
    }
    if (part == RazrPart.all && pressedKey != null) {
      _drawPressed(canvas, pressedKey!);
    }

    canvas.restore();
  }

  // ---- helpers ----
  Paint _fill(Color c) => Paint()..color = c..isAntiAlias = true;
  Paint _stroke(Color c, [double w = 1]) => Paint()
    ..color = c..style = PaintingStyle.stroke..strokeWidth = w
    ..isAntiAlias = true;
  RRect _rr(double l, double t, double r, double b, double rad) =>
      RRect.fromLTRBR(l, t, r, b, Radius.circular(rad));
  Rect _rc(double l, double t, double r, double b) => Rect.fromLTRB(l, t, r, b);

  void _gradRR(Canvas c, RRect rr, Gradient g) =>
      c.drawRRect(rr, Paint()..shader = g.createShader(rr.outerRect)..isAntiAlias = true);
  void _gradOval(Canvas c, Rect r, Gradient g) =>
      c.drawOval(r, Paint()..shader = g.createShader(r)..isAntiAlias = true);

  void _shadowRR(Canvas c, RRect rr, double sigma, double oy) => c.drawRRect(
      rr.shift(Offset(0, oy)),
      Paint()..color = const Color(0x37000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma));
  void _shadowOval(Canvas c, Rect r, double sigma, double oy) => c.drawOval(
      r.shift(Offset(0, oy)),
      Paint()..color = const Color(0x2D000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma));

  void _poly(Canvas c, List<Offset> pts, Color col) =>
      c.drawPath(Path()..addPolygon(pts, true), _fill(col));

  void _text(Canvas c, String s, double cx, double cy, double size, Color col,
      {FontWeight w = FontWeight.w700, double ls = 0, bool leftAnchor = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              color: col, fontSize: size, fontWeight: w, letterSpacing: ls)),
      textDirection: TextDirection.ltr,
    )..layout();
    final ox = leftAnchor ? cx : cx - tp.width / 2;
    tp.paint(c, Offset(ox, cy - tp.height / 2));
  }

  // ---- top flip ----
  void _top(Canvas c) {
    final body = _rr(7, 6, 101, 150, 9);
    _shadowRR(c, body, 4, 3);
    _gradRR(c, body, _silver);
    c.drawRRect(body, _stroke(_edge, 1));
    c.drawLine(const Offset(11, 10), const Offset(11, 146), _stroke(_hi, 1));

    for (var i = 0; i < 6; i++) {
      c.drawOval(_rc(38 + i * 5, 11, 39.6 + i * 5, 12.6),
          _fill(const Color(0xFFA6ABB0)));
    }
    _text(c, 'MOTOROLA', 53, 18, 5.2, const Color(0xFF33373B), ls: 0.4);

    final glass = _rr(13, 24, 95, 144, 5);
    _gradRR(c, glass, _glass);
    c.drawRRect(glass, _stroke(const Color(0xFF63686E), 1.2));
    _gradRR(c, _rr(17, 28, 91, 140, 3), _lcd);

    if (display.isNotEmpty) {
      _text(c, display, 22, 42, 8, const Color(0xFFDCEAE0),
          w: FontWeight.w500, ls: 1, leftAnchor: true);
    }

    c.save();
    c.clipRRect(glass);
    c.restore();
  }

  // ---- hinge ----
  void _hinge(Canvas c) {
    // mic dot on the keypad half
    c.drawOval(_rc(89, 165, 91.4, 167.4), _fill(const Color(0xFF7C8288)));

    // latch tab hanging from the screen half
    final tab = _rr(47, 145, 61, 152, 2);
    _gradRR(c, tab, _keyMetal);
    c.drawRRect(tab, _stroke(_edge, 0.7));
    c.drawLine(const Offset(49, 147.2), const Offset(59, 147.2),
        _stroke(const Color(0x88FFFFFF), 0.6));
    c.drawLine(const Offset(49, 150.5), const Offset(59, 150.5),
        _stroke(const Color(0x22000000), 0.5));

    // cylindrical barrel that protrudes past both sides
    final barrel = _rr(4, 148, 104, 162, 7);
    _shadowRR(c, barrel, 2.5, 1.5);
    _gradRR(c, barrel, _hingeGrad);
    c.drawRRect(barrel, _stroke(_edge, 1));
    c.drawLine(const Offset(12, 152.5), const Offset(96, 152.5),
        _stroke(const Color(0xAAFFFFFF), 0.7));
    c.drawLine(const Offset(12, 156.5), const Offset(96, 156.5),
        _stroke(const Color(0x26000000), 0.7));

    for (final capRect in [_rc(4, 148, 16, 162), _rc(92, 148, 104, 162)]) {
      _gradOval(c, capRect, _capDome);
      c.drawOval(capRect, _stroke(_edge, 0.9));
    }
  }

  // ---- bottom ----
  void _bottom(Canvas c) {
    final body = _rr(7, 160, 101, 296, 9);
    _shadowRR(c, body, 4, 3);
    _gradRR(c, body, _silver);
    c.drawRRect(body, _stroke(_edge, 1));
    c.drawLine(const Offset(11, 164), const Offset(11, 292), _stroke(_hi, 1));

    _softKeys(c);
    _sendEnd(c);
    _dpad(c);
    _keypad(c);
    _grille(c);
  }

  void _softKeys(Canvas c) {
    for (final l in [14.0, 76.0]) {
      final k = _rr(l, 166, l + 18, 182, 4);
      _gradRR(c, k, _keyMetal);
      c.drawRRect(k, _stroke(_edge, 0.8));
    }
    // globe (green, left)
    const g = Color(0xFF2E9E43);
    c.drawOval(_rc(18, 169, 28, 179), _stroke(g, 1));
    c.drawLine(const Offset(18, 174), const Offset(28, 174), _stroke(g, 0.8));
    c.drawLine(const Offset(23, 169), const Offset(23, 179), _stroke(g, 0.8));
    // envelope (orange, right)
    const o = Color(0xFFD2521F);
    c.drawRect(_rc(80, 171, 92, 178), _stroke(o, 0.9));
    c.drawLine(const Offset(80, 171), const Offset(86, 175), _stroke(o, 0.8));
    c.drawLine(const Offset(92, 171), const Offset(86, 175), _stroke(o, 0.8));
  }

  void _domeKey(Canvas c, Rect r, RadialGradient g, Color gloss) {
    _shadowOval(c, r, 1.3, 0.8);
    _gradOval(c, r, g);
    c.drawOval(
      Rect.fromLTWH(r.left + 2, r.top + 1.5, r.width * 0.42, r.height * 0.34),
      _fill(gloss),
    );
  }

  void _sendEnd(Canvas c) {
    _domeKey(c, _rc(16, 186, 30, 200), _greenDome, const Color(0xFFCFEBD5));
    _domeKey(c, _rc(78, 186, 92, 200), _orangeDome, const Color(0xFFF5D8C8));
    // send handset glyph
    _poly(c, const [
      Offset(20, 190), Offset(24, 190), Offset(23, 193),
      Offset(24, 196), Offset(20, 196), Offset(21, 193),
    ], Colors.white);
    // end power glyph
    c.drawOval(_rc(81.5, 189.5, 88.5, 196.5), _stroke(Colors.white, 0.9));
    c.drawLine(const Offset(85, 188.5), const Offset(85, 192),
        _stroke(Colors.white, 0.9));
  }

  void _dpad(Canvas c) {
    const cx = 54.0, cy = 190.0, r = 15.0;
    final ring = Rect.fromCircle(center: const Offset(cx, cy), radius: r);
    _shadowOval(c, ring, 2, 1);
    _gradOval(c, ring, _dpadDome);
    c.drawOval(ring, _stroke(const Color(0xFF9297A0), 1.2));

    _poly(c, const [Offset(cx, cy - 11), Offset(cx - 2.6, cy - 7.5), Offset(cx + 2.6, cy - 7.5)], _arrow);
    _poly(c, const [Offset(cx, cy + 11), Offset(cx - 2.6, cy + 7.5), Offset(cx + 2.6, cy + 7.5)], _arrow);
    _poly(c, const [Offset(cx - 11, cy), Offset(cx - 7.5, cy - 2.6), Offset(cx - 7.5, cy + 2.6)], _arrow);
    _poly(c, const [Offset(cx + 11, cy), Offset(cx + 7.5, cy - 2.6), Offset(cx + 7.5, cy + 2.6)], _arrow);

    final ok = Rect.fromCircle(center: const Offset(cx, cy), radius: 6);
    _gradOval(c, ok, _okDome);
    c.drawOval(ok, _stroke(const Color(0xFF8FA394), 1));
  }

  void _keypad(Canvas c) {
    const gx0 = 13.0, gy0 = 208.0, gx1 = 95.0, gy1 = 290.0;
    final pad = _rr(gx0, gy0, gx1, gy1, 5);
    _gradRR(c, pad, _plate);
    c.drawRRect(pad, _stroke(_edge, 0.8));

    final cols = [gx0, gx0 + (gx1 - gx0) / 3, gx0 + 2 * (gx1 - gx0) / 3, gx1];
    final rows = [for (var i = 0; i < 5; i++) gy0 + (gy1 - gy0) * i / 4];
    for (var i = 1; i < 3; i++) {
      c.drawLine(Offset(cols[i], gy0 + 2), Offset(cols[i], gy1 - 2),
          _stroke(const Color(0x28000000), 0.7));
      c.drawLine(Offset(cols[i] + 0.6, gy0 + 2), Offset(cols[i] + 0.6, gy1 - 2),
          _stroke(const Color(0x66FFFFFF), 0.5));
    }
    for (var i = 1; i < 4; i++) {
      c.drawLine(Offset(gx0 + 2, rows[i]), Offset(gx1 - 2, rows[i]),
          _stroke(const Color(0x28000000), 0.7));
      c.drawLine(Offset(gx0 + 2, rows[i] + 0.6), Offset(gx1 - 2, rows[i] + 0.6),
          _stroke(const Color(0x66FFFFFF), 0.5));
    }

    const labels = [
      ['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['*', '0', '#'],
    ];
    const subs = [
      ['', 'ABC', 'DEF'], ['GHI', 'JKL', 'MNO'],
      ['PQRS', 'TUV', 'WXYZ'], ['', '+', ''],
    ];
    for (var r = 0; r < 4; r++) {
      for (var col = 0; col < 3; col++) {
        final ccx = (cols[col] + cols[col + 1]) / 2;
        final ccy = (rows[r] + rows[r + 1]) / 2;
        if (subs[r][col].isNotEmpty) {
          _text(c, labels[r][col], ccx - 4, ccy, 9, _ink);
          _text(c, subs[r][col], ccx + 1, ccy - 3.5, 3.4, _sub,
              w: FontWeight.w500, leftAnchor: true);
        } else {
          _text(c, labels[r][col], ccx, ccy, 9, _ink);
        }
      }
    }
  }

  void _grille(Canvas c) {
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(40, 286 + i * 1.4), Offset(68, 286 + i * 1.4),
          _stroke(const Color(0xFFAEB3B8), 0.6));
    }
  }

  // ---- pressed feedback ----
  void _drawPressed(Canvas c, String k) {
    final shade = Paint()..color = const Color(0x3A000000)..isAntiAlias = true;
    final innerShadow = _stroke(const Color(0x40000000), 1.4);
    switch (k) {
      case 'soft_left':
        _pressRR(c, _rr(14, 166, 32, 182, 4), shade, innerShadow);
        return;
      case 'soft_right':
        _pressRR(c, _rr(76, 166, 94, 182, 4), shade, innerShadow);
        return;
      case 'send':
        _pressOval(c, _rc(16, 186, 30, 200), shade, innerShadow);
        return;
      case 'end':
        _pressOval(c, _rc(78, 186, 92, 200), shade, innerShadow);
        return;
      case 'up':
      case 'down':
      case 'left':
      case 'right':
      case 'ok':
        _pressOval(c, Rect.fromCircle(center: const Offset(54, 190), radius: 15),
            shade, innerShadow);
        return;
    }
    final cell = numCell(k);
    if (cell != null) {
      _pressRR(c, _rr(cell.left + 1, cell.top + 1, cell.right - 1, cell.bottom - 1, 3),
          shade, innerShadow);
    }
  }

  void _pressRR(Canvas c, RRect rr, Paint shade, Paint inner) {
    c.drawRRect(rr, shade);
    c.drawRRect(rr.deflate(0.7), inner);
  }

  void _pressOval(Canvas c, Rect r, Paint shade, Paint inner) {
    c.drawOval(r, shade);
    c.drawOval(r.deflate(0.7), inner);
  }

  /// Rect of a number-pad key ('1'..'9','*','0','#'), or null.
  static Rect? numCell(String key) {
    for (var r = 0; r < 4; r++) {
      for (var col = 0; col < 3; col++) {
        if (labels[r][col] == key) {
          const cw = (padR - padL) / 3, ch = (padB - padT) / 4;
          return Rect.fromLTRB(
              padL + col * cw, padT + r * ch, padL + (col + 1) * cw, padT + (r + 1) * ch);
        }
      }
    }
    return null;
  }

  @override
  bool shouldRepaint(covariant RazrPhonePainter old) =>
      old.pressedKey != pressedKey ||
      old.display != display ||
      old.part != part;
}
