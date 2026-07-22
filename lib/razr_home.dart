import 'dart:async';
import 'package:flutter/material.dart';

/// Classic Motorola RAZR V3 idle home screen over a retro wallpaper:
/// status bar (signal / carrier / battery), a live clock, the date, and the
/// soft-key labels (Menu / Names) along the bottom.
class HomeScreen extends StatefulWidget {
  final String carrier;
  const HomeScreen({super.key, this.carrier = 'RETRO'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
        const Duration(seconds: 1), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/wallpaper.png', fit: BoxFit.cover),
        // scrim so text stays legible on any wallpaper
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x99000000), Color(0x22000000), Color(0xAA000000)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
        CustomPaint(
          painter: _HomePainter(_now, widget.carrier),
          size: Size.infinite,
        ),
      ],
    );
  }
}

class _HomePainter extends CustomPainter {
  final DateTime now;
  final String carrier;
  const _HomePainter(this.now, this.carrier);

  static const _fg = Color(0xFFF2F7FF);
  static const _dim = Color(0xFFAFC1DA);
  static const _accent = Color(0xFFCFE0FF);

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    _statusBar(c, w, h);
    _clock(c, w, h);
    _softKeys(c, w, h);
  }

  void _statusBar(Canvas c, double w, double h) {
    final base = h * 0.135;
    const filled = 4;
    for (var i = 0; i < 5; i++) {
      final bx = w * 0.06 + i * w * 0.032;
      final bh = h * (0.03 + i * 0.018);
      c.drawRect(
        Rect.fromLTWH(bx, base - bh, w * 0.022, bh),
        Paint()..color = i < filled ? _accent : const Color(0x33CFE0FF),
      );
    }
    _text(c, carrier, w / 2, h * 0.075, h * 0.075, _dim,
        weight: FontWeight.w600, ls: 1);

    final bw = w * 0.13, bh = h * 0.055;
    final bx = w * 0.94 - bw, by = h * 0.055;
    c.drawRect(Rect.fromLTWH(bx, by, bw, bh),
        Paint()..color = _accent..style = PaintingStyle.stroke..strokeWidth = h * 0.006);
    c.drawRect(Rect.fromLTWH(bx + bw, by + bh * 0.28, w * 0.012, bh * 0.44),
        Paint()..color = _accent);
    for (var i = 0; i < 3; i++) {
      c.drawRect(
        Rect.fromLTWH(bx + bw * (0.12 + i * 0.29), by + bh * 0.22, bw * 0.22, bh * 0.56),
        Paint()..color = _accent,
      );
    }
  }

  void _clock(Canvas c, double w, double h) {
    String two(int v) => v.toString().padLeft(2, '0');
    // size to width so HH:MM always fits regardless of screen aspect
    _text(c, '${two(now.hour)}:${two(now.minute)}', w / 2, h * 0.42, w * 0.32, _fg,
        weight: FontWeight.w700, ls: 1);

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    _text(c, '${days[now.weekday - 1]} ${now.day} ${months[now.month - 1]}',
        w / 2, h * 0.60, h * 0.085, _dim, weight: FontWeight.w500);
  }

  void _softKeys(Canvas c, double w, double h) {
    final barTop = h * 0.83;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, barTop, w * 0.92, h * 0.14),
        Radius.circular(h * 0.02),
      ),
      Paint()..color = const Color(0x33000000),
    );
    final ly = barTop + h * 0.07;
    _text(c, 'Menu', w * 0.20, ly, h * 0.075, _fg, weight: FontWeight.w600);
    _text(c, 'Names', w * 0.80, ly, h * 0.075, _fg, weight: FontWeight.w600);
    final cx = w / 2, s = h * 0.02;
    for (final dx in [-s * 1.3, s * 0.3]) {
      for (final dy in [-s * 1.3, s * 0.3]) {
        c.drawRect(Rect.fromLTWH(cx + dx, ly + dy, s, s), Paint()..color = _accent);
      }
    }
  }

  void _text(Canvas c, String s, double cx, double cy, double size, Color col,
      {FontWeight weight = FontWeight.w400, double ls = 0}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
            color: col, fontSize: size, fontWeight: weight, letterSpacing: ls),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _HomePainter old) =>
      old.now.minute != now.minute ||
      old.now.hour != now.hour ||
      old.carrier != carrier;
}
