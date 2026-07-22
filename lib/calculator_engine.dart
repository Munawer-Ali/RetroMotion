/// Pure calculator logic for the RAZR Calculator app — no Flutter dependency,
/// so it can be unit-tested in isolation.
///
/// Operators are the display symbols: '+', '−', '×', '÷'.
class CalculatorEngine {
  String display = '0';
  double? _acc;
  String? op;
  bool _fresh = true; // next digit starts a new number

  void clear() {
    display = '0';
    _acc = null;
    op = null;
    _fresh = true;
  }

  void inputDigit(String d) {
    assert(d.length == 1 && '0123456789'.contains(d));
    if (_fresh || display == '0') {
      display = d;
    } else if (display.length < 11) {
      display += d;
    }
    _fresh = false;
  }

  void inputDecimal() {
    if (_fresh) {
      display = '0.';
    } else if (!display.contains('.')) {
      display += '.';
    }
    _fresh = false;
  }

  void setOperator(String symbol) {
    final cur = double.tryParse(display) ?? 0;
    if (_acc == null) {
      _acc = cur;
    } else if (op != null && !_fresh) {
      _acc = _eval(_acc!, cur, op!);
      display = format(_acc!);
    }
    op = symbol;
    _fresh = true;
  }

  void equals() {
    if (_acc != null && op != null) {
      final cur = double.tryParse(display) ?? 0;
      display = format(_eval(_acc!, cur, op!));
      _acc = null;
      op = null;
      _fresh = true;
    }
  }

  static double _eval(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? double.nan : a / b;
    }
    return b;
  }

  static String format(double v) {
    if (!v.isFinite) return 'Error';
    if (v == v.truncateToDouble() && v.abs() < 1e12) return v.toInt().toString();
    var s = v.toString();
    if (s.length > 11) s = v.toStringAsPrecision(8);
    return s;
  }
}
