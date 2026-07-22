import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'razr_phone.dart';
import 'razr_home.dart';
import 'calculator_engine.dart';

/// One app entry in the menu grid.
class AppEntry {
  final String name;
  final String icon; // glyph id drawn by [_glyph]
  const AppEntry(this.name, this.icon);
}

const kApps = <AppEntry>[
  AppEntry('Messages', 'mail'),
  AppEntry('Contacts', 'person'),
  AppEntry('Recent', 'phone'),
  AppEntry('Camera', 'camera'),
  AppEntry('Media', 'music'),
  AppEntry('Games', 'game'),
  AppEntry('Web', 'globe'),
  AppEntry('Calculator', 'calc'),
  AppEntry('Settings', 'gear'),
  AppEntry('Clock', 'clock'),
  AppEntry('Alarm', 'alarm'),
  AppEntry('Calendar', 'calendar'),
];

enum _Screen { home, menu, dialer, app, call, calc }

/// The phone "OS": owns screen state and routes key presses from [RazrPhone]
/// to navigate between home, menu (app grid), dialer, an app, and a call.
class PhoneOS extends StatefulWidget {
  const PhoneOS({super.key});

  @override
  State<PhoneOS> createState() => _PhoneOSState();
}

class _PhoneOSState extends State<PhoneOS> {
  _Screen _s = _Screen.home;
  int _sel = 0; // menu selection
  int _appIndex = 0;
  String _num = '';
  final CalculatorEngine _calc = CalculatorEngine();

  static bool _isDigit(String k) => k.length == 1 && '0123456789*#'.contains(k);
  static bool _isNum(String k) => k.length == 1 && '0123456789'.contains(k);

  void _key(String k) {
    setState(() {
      switch (_s) {
        case _Screen.home:
          if (_isDigit(k)) {
            _num = k;
            _s = _Screen.dialer;
          } else if (k == 'soft_left' || k == 'ok') {
            _s = _Screen.menu;
          } else if (k == 'send') {
            _num = '';
            _s = _Screen.dialer;
          }
          break;

        case _Screen.menu:
          final n = kApps.length;
          if (k == 'left' && _sel % 3 > 0) _sel--;
          if (k == 'right' && _sel % 3 < 2 && _sel + 1 < n) _sel++;
          if (k == 'up' && _sel - 3 >= 0) _sel -= 3;
          if (k == 'down' && _sel + 3 < n) _sel += 3;
          if (k == 'ok' || k == 'send') {
            if (kApps[_sel].icon == 'calc') {
              _calc.clear();
              _s = _Screen.calc;
            } else {
              _appIndex = _sel;
              _s = _Screen.app;
            }
          }
          if (k == 'end' || k == 'soft_right') _s = _Screen.home;
          break;

        case _Screen.calc:
          if (k == 'end' || k == 'soft_right') {
            _s = _Screen.menu;
          } else if (k == 'soft_left') {
            _calc.clear();
          } else if (_isNum(k)) {
            _calc.inputDigit(k);
          } else if (k == '*') {
            _calc.inputDecimal();
          } else if (k == 'up') {
            _calc.setOperator('+');
          } else if (k == 'down') {
            _calc.setOperator('−');
          } else if (k == 'left') {
            _calc.setOperator('÷');
          } else if (k == 'right') {
            _calc.setOperator('×');
          } else if (k == 'ok' || k == '#' || k == 'send') {
            _calc.equals();
          }
          break;

        case _Screen.dialer:
          if (_isDigit(k)) {
            if (_num.length < 15) _num += k;
          } else if (k == 'end') {
            if (_num.isEmpty) {
              _s = _Screen.home;
            } else {
              _num = _num.substring(0, _num.length - 1);
            }
          } else if (k == 'soft_right') {
            _s = _Screen.home;
          } else if ((k == 'send' || k == 'soft_left') && _num.isNotEmpty) {
            _s = _Screen.call;
          }
          break;

        case _Screen.app:
          if (k == 'end' || k == 'soft_right') _s = _Screen.menu;
          break;

        case _Screen.call:
          if (k == 'end') {
            _s = _Screen.home;
            _num = '';
          }
          break;
      }
    });
  }

  Widget _screen() {
    switch (_s) {
      case _Screen.home:
        return const HomeScreen();
      case _Screen.menu:
        return MenuScreen(selected: _sel);
      case _Screen.dialer:
        return DialerScreen(number: _num);
      case _Screen.app:
        return AppScreen(app: kApps[_appIndex]);
      case _Screen.call:
        return CallScreen(number: _num);
      case _Screen.calc:
        return CalcScreen(display: _calc.display, op: _calc.op);
    }
  }

  @override
  Widget build(BuildContext context) =>
      RazrPhone(onKey: _key, screen: _screen());
}

// ---------------------------------------------------------------------------
// Screens (each a CustomPaint over a dark themed background)
// ---------------------------------------------------------------------------

const _fg = Color(0xFFF2F7FF);
const _dim = Color(0xFFAFC1DA);
const _accent = Color(0xFFCFE0FF);

BoxDecoration _bg([Color a = const Color(0xFF0B1420), Color b = const Color(0xFF04070C)]) =>
    BoxDecoration(
      gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [a, b]),
    );

class MenuScreen extends StatelessWidget {
  final int selected;
  const MenuScreen({super.key, required this.selected});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _bg(),
        child: CustomPaint(painter: _MenuPainter(selected), size: Size.infinite),
      );
}

class DialerScreen extends StatelessWidget {
  final String number;
  const DialerScreen({super.key, required this.number});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _bg(),
        child: CustomPaint(painter: _DialerPainter(number), size: Size.infinite),
      );
}

class AppScreen extends StatelessWidget {
  final AppEntry app;
  const AppScreen({super.key, required this.app});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _bg(),
        child: CustomPaint(painter: _AppPainter(app), size: Size.infinite),
      );
}

class CallScreen extends StatelessWidget {
  final String number;
  const CallScreen({super.key, required this.number});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _bg(const Color(0xFF0C2418), const Color(0xFF041008)),
        child: CustomPaint(painter: _CallPainter(number), size: Size.infinite),
      );
}

class CalcScreen extends StatelessWidget {
  final String display;
  final String? op;
  const CalcScreen({super.key, required this.display, this.op});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _bg(),
        child: CustomPaint(painter: _CalcPainter(display, op), size: Size.infinite),
      );
}

// ---- painters ----

void _text(Canvas c, String s, double cx, double cy, double size, Color col,
    {FontWeight weight = FontWeight.w500, double ls = 0, bool center = true}) {
  final tp = TextPainter(
    text: TextSpan(
        text: s,
        style: TextStyle(color: col, fontSize: size, fontWeight: weight, letterSpacing: ls)),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, Offset(center ? cx - tp.width / 2 : cx, cy - tp.height / 2));
}

void _softbar(Canvas c, double w, double h, String left, String right) {
  final top = h * 0.86;
  c.drawRect(Rect.fromLTWH(0, top, w, h - top), Paint()..color = const Color(0x33000000));
  _text(c, left, w * 0.04, top + h * 0.07, h * 0.07, _fg, weight: FontWeight.w600, center: false);
  final tp = TextPainter(
    text: TextSpan(text: right, style: TextStyle(color: _fg, fontSize: h * 0.07, fontWeight: FontWeight.w600)),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, Offset(w * 0.96 - tp.width, top + h * 0.07 - tp.height / 2));
}

class _MenuPainter extends CustomPainter {
  final int sel;
  const _MenuPainter(this.sel);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    _text(c, 'Menu', w / 2, h * 0.07, h * 0.075, _dim, weight: FontWeight.w600, ls: 1);

    final rows = (kApps.length / 3).ceil();
    final gx = w * 0.10, gy = h * 0.15, cw = w * 0.80 / 3, ch = h * 0.64 / rows;
    for (var i = 0; i < kApps.length; i++) {
      final col = i % 3, row = i ~/ 3;
      final cell = Rect.fromLTWH(gx + col * cw, gy + row * ch, cw, ch);
      if (i == sel) {
        c.drawRRect(
          RRect.fromRectAndRadius(cell.deflate(cw * 0.06), Radius.circular(h * 0.02)),
          Paint()..color = const Color(0x334D8AE0),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(cell.deflate(cw * 0.06), Radius.circular(h * 0.02)),
          Paint()..color = _accent..style = PaintingStyle.stroke..strokeWidth = h * 0.004,
        );
      }
      final ic = Rect.fromCenter(
          center: cell.center, width: cw * 0.5, height: cw * 0.5);
      _glyph(c, kApps[i].icon, ic, i == sel ? _fg : _dim);
    }
    _softbar(c, w, h, 'Select', 'Back');
    _text(c, kApps[sel].name, w / 2, h * 0.80, h * 0.06, _accent, weight: FontWeight.w600);
  }

  @override
  bool shouldRepaint(covariant _MenuPainter old) => old.sel != sel;
}

class _DialerPainter extends CustomPainter {
  final String number;
  const _DialerPainter(this.number);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    _text(c, 'Enter number', w / 2, h * 0.12, h * 0.06, _dim);
    final shown = number.isEmpty ? '' : number;
    // fit to width so long numbers never overflow
    final byWidth = shown.isEmpty ? w * 0.18 : (w * 0.9) / (shown.length * 0.62);
    final fs = math.min(w * 0.18, byWidth);
    _text(c, shown, w / 2, h * 0.42, fs, _fg, weight: FontWeight.w700, ls: 1);
    // blinking-ish cursor bar
    if (shown.isEmpty) {
      c.drawRect(Rect.fromLTWH(w / 2 - w * 0.01, h * 0.37, w * 0.02, h * 0.10),
          Paint()..color = _accent);
    }
    _softbar(c, w, h, number.isEmpty ? '' : 'Call', 'Back');
  }

  @override
  bool shouldRepaint(covariant _DialerPainter old) => old.number != number;
}

class _AppPainter extends CustomPainter {
  final AppEntry app;
  const _AppPainter(this.app);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    _text(c, app.name, w / 2, h * 0.12, h * 0.075, _fg, weight: FontWeight.w600);
    _glyph(c, app.icon,
        Rect.fromCenter(center: Offset(w / 2, h * 0.42), width: w * 0.34, height: w * 0.34),
        _accent);
    _text(c, 'Coming soon', w / 2, h * 0.66, h * 0.06, _dim);
    _softbar(c, w, h, '', 'Back');
  }

  @override
  bool shouldRepaint(covariant _AppPainter old) => old.app != app;
}

class _CallPainter extends CustomPainter {
  final String number;
  const _CallPainter(this.number);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    _text(c, 'Calling…', w / 2, h * 0.20, h * 0.07, const Color(0xFF8FE0A8));
    _text(c, number, w / 2, h * 0.40, h * 0.11, _fg, weight: FontWeight.w700, ls: 1);
    _glyph(c, 'phone',
        Rect.fromCenter(center: Offset(w / 2, h * 0.62), width: w * 0.14, height: w * 0.14),
        const Color(0xFF8FE0A8));
    _softbar(c, w, h, '', 'End');
  }

  @override
  bool shouldRepaint(covariant _CallPainter old) => old.number != number;
}

class _CalcPainter extends CustomPainter {
  final String display;
  final String? op;
  const _CalcPainter(this.display, this.op);

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    _text(c, 'Calculator', w * 0.06, h * 0.08, h * 0.06, _dim,
        weight: FontWeight.w600, center: false);

    // result box
    final box = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.15, w * 0.88, h * 0.24),
        Radius.circular(h * 0.02));
    c.drawRRect(box, Paint()..color = const Color(0x33000000));
    c.drawRRect(
        box,
        Paint()
          ..color = const Color(0x330091FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.004);

    // pending accumulator/operator hint (small, top-right of box)
    if (op != null) {
      _text(c, op!, w * 0.86, h * 0.205, h * 0.055, _accent,
          weight: FontWeight.w700);
    }

    // right-aligned display, fit to width
    final maxW = w * 0.80;
    var fs = h * 0.16;
    final tp = _layout(display, fs, FontWeight.w700);
    if (tp.width > maxW) fs = fs * maxW / tp.width;
    final tp2 = _layout(display, fs, FontWeight.w700);
    tp2.paint(c, Offset(w * 0.90 - tp2.width, h * 0.27 - tp2.height / 2));

    // operator legend (which D-pad key does what)
    final oy = h * 0.52;
    final ops = [
      ['▲', '+'],
      ['▼', '−'],
      ['◀', '÷'],
      ['▶', '×'],
    ];
    for (var i = 0; i < 4; i++) {
      final x = w * (0.16 + i * 0.22);
      final active = op == ops[i][1];
      final col = active ? _accent : _dim;
      _text(c, ops[i][0], x, oy, h * 0.05, col);
      _text(c, ops[i][1], x, oy + h * 0.07, h * 0.06, col,
          weight: FontWeight.w700);
    }
    _text(c, 'OK =   ✳ .', w / 2, h * 0.70, h * 0.05, _dim);

    _softbar(c, w, h, 'Clear', 'Back');
  }

  TextPainter _layout(String s, double size, FontWeight weight) => TextPainter(
        text: TextSpan(
            text: s,
            style: TextStyle(color: _fg, fontSize: size, fontWeight: weight, letterSpacing: 1)),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  bool shouldRepaint(covariant _CalcPainter old) =>
      old.display != display || old.op != op;
}

// ---- simple line-art glyphs ----
void _glyph(Canvas c, String id, Rect r, Color col) {
  final p = Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = r.width * 0.08
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;
  final f = Paint()..color = col..isAntiAlias = true;
  final cx = r.center.dx, cy = r.center.dy, s = r.width;
  switch (id) {
    case 'mail':
      c.drawRect(Rect.fromCenter(center: r.center, width: s * 0.9, height: s * 0.6), p);
      c.drawPath(
          Path()
            ..moveTo(cx - s * 0.45, cy - s * 0.3)
            ..lineTo(cx, cy + s * 0.05)
            ..lineTo(cx + s * 0.45, cy - s * 0.3),
          p);
      break;
    case 'person':
      c.drawCircle(Offset(cx, cy - s * 0.22), s * 0.18, p);
      c.drawArc(Rect.fromLTWH(cx - s * 0.32, cy + s * 0.02, s * 0.64, s * 0.6),
          3.4, 2.5, false, p);
      break;
    case 'phone':
      c.drawPath(
          Path()
            ..moveTo(cx - s * 0.35, cy - s * 0.35)
            ..cubicTo(cx - s * 0.1, cy + s * 0.1, cx + s * 0.1, cy + s * 0.3,
                cx + s * 0.4, cy + s * 0.4)
            ..lineTo(cx + s * 0.4, cy + s * 0.15)
            ..lineTo(cx + s * 0.15, cy + s * 0.05)
            ..lineTo(cx + s * 0.02, cy + s * 0.18)
            ..moveTo(cx - s * 0.35, cy - s * 0.35)
            ..lineTo(cx - s * 0.12, cy - s * 0.42)
            ..lineTo(cx - s * 0.02, cy - s * 0.18),
          p);
      break;
    case 'camera':
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: r.center, width: s * 0.9, height: s * 0.62),
              Radius.circular(s * 0.08)),
          p);
      c.drawCircle(r.center, s * 0.16, p);
      c.drawRect(Rect.fromLTWH(cx - s * 0.18, cy - s * 0.4, s * 0.2, s * 0.1), f);
      break;
    case 'music':
      c.drawLine(Offset(cx - s * 0.1, cy - s * 0.35), Offset(cx - s * 0.1, cy + s * 0.25), p);
      c.drawLine(Offset(cx + s * 0.28, cy - s * 0.42), Offset(cx + s * 0.28, cy + s * 0.15), p);
      c.drawLine(Offset(cx - s * 0.1, cy - s * 0.35), Offset(cx + s * 0.28, cy - s * 0.42), p);
      c.drawCircle(Offset(cx - s * 0.22, cy + s * 0.25), s * 0.12, p);
      c.drawCircle(Offset(cx + s * 0.16, cy + s * 0.15), s * 0.12, p);
      break;
    case 'game':
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: r.center, width: s * 0.9, height: s * 0.5),
              Radius.circular(s * 0.22)),
          p);
      c.drawLine(Offset(cx - s * 0.28, cy - s * 0.06), Offset(cx - s * 0.28, cy + s * 0.14), p);
      c.drawLine(Offset(cx - s * 0.38, cy + s * 0.04), Offset(cx - s * 0.18, cy + s * 0.04), p);
      c.drawCircle(Offset(cx + s * 0.26, cy - s * 0.02), s * 0.05, f);
      c.drawCircle(Offset(cx + s * 0.34, cy + s * 0.1), s * 0.05, f);
      break;
    case 'globe':
      c.drawCircle(r.center, s * 0.4, p);
      c.drawLine(Offset(cx - s * 0.4, cy), Offset(cx + s * 0.4, cy), p);
      c.drawOval(Rect.fromCenter(center: r.center, width: s * 0.4, height: s * 0.8), p);
      break;
    case 'gear':
      c.drawCircle(r.center, s * 0.22, p);
      for (var i = 0; i < 8; i++) {
        final a = i * 3.14159 / 4;
        c.drawLine(
          Offset(cx + s * 0.3 * _cos(a), cy + s * 0.3 * _sin(a)),
          Offset(cx + s * 0.42 * _cos(a), cy + s * 0.42 * _sin(a)),
          p..strokeWidth = s * 0.1,
        );
      }
      break;
    case 'clock':
      c.drawCircle(r.center, s * 0.4, p);
      c.drawLine(r.center, Offset(cx, cy - s * 0.28), p);
      c.drawLine(r.center, Offset(cx + s * 0.2, cy), p);
      break;
    case 'calc':
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: r.center, width: s * 0.7, height: s * 0.9),
              Radius.circular(s * 0.08)),
          p);
      c.drawRect(Rect.fromLTWH(cx - s * 0.26, cy - s * 0.36, s * 0.52, s * 0.18), p);
      for (var gy = 0; gy < 2; gy++) {
        for (var gx = 0; gx < 3; gx++) {
          c.drawCircle(
              Offset(cx - s * 0.2 + gx * s * 0.2, cy + s * 0.02 + gy * s * 0.2),
              s * 0.035, f);
        }
      }
      break;
    case 'alarm':
      c.drawCircle(r.center, s * 0.32, p);
      c.drawLine(r.center, Offset(cx, cy - s * 0.2), p);
      c.drawLine(r.center, Offset(cx + s * 0.15, cy), p);
      c.drawLine(Offset(cx - s * 0.4, cy - s * 0.34), Offset(cx - s * 0.2, cy - s * 0.5), p);
      c.drawLine(Offset(cx + s * 0.4, cy - s * 0.34), Offset(cx + s * 0.2, cy - s * 0.5), p);
      break;
    case 'calendar':
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: r.center, width: s * 0.86, height: s * 0.76),
              Radius.circular(s * 0.06)),
          p);
      c.drawLine(Offset(cx - s * 0.43, cy - s * 0.16), Offset(cx + s * 0.43, cy - s * 0.16), p);
      c.drawLine(Offset(cx - s * 0.24, cy - s * 0.48), Offset(cx - s * 0.24, cy - s * 0.3), p);
      c.drawLine(Offset(cx + s * 0.24, cy - s * 0.48), Offset(cx + s * 0.24, cy - s * 0.3), p);
      break;
  }
}

double _cos(double a) => math.cos(a);
double _sin(double a) => math.sin(a);
