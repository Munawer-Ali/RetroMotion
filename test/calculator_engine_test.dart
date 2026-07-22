import 'package:flutter_test/flutter_test.dart';
import 'package:retromotion/calculator_engine.dart';

void main() {
  late CalculatorEngine calc;
  setUp(() => calc = CalculatorEngine());

  void type(String digits) {
    for (final d in digits.split('')) {
      calc.inputDigit(d);
    }
  }

  test('starts at zero', () {
    expect(calc.display, '0');
  });

  test('digits replace the leading zero and append', () {
    type('12');
    expect(calc.display, '12');
  });

  test('addition', () {
    type('12');
    calc.setOperator('+');
    type('7');
    calc.equals();
    expect(calc.display, '19');
  });

  test('subtraction uses the display minus symbol', () {
    type('50');
    calc.setOperator('−');
    type('8');
    calc.equals();
    expect(calc.display, '42');
  });

  test('multiplication', () {
    type('6');
    calc.setOperator('×');
    type('7');
    calc.equals();
    expect(calc.display, '42');
  });

  test('division producing a decimal', () {
    type('10');
    calc.setOperator('÷');
    type('4');
    calc.equals();
    expect(calc.display, '2.5');
  });

  test('division by zero shows Error', () {
    type('5');
    calc.setOperator('÷');
    type('0');
    calc.equals();
    expect(calc.display, 'Error');
  });

  test('chained operators evaluate left to right', () {
    // 2 + 3 × 4  ->  (2 + 3) then × 4 = 20 (no precedence, like the phone)
    type('2');
    calc.setOperator('+');
    type('3');
    calc.setOperator('×'); // applies pending +, display becomes 5
    expect(calc.display, '5');
    type('4');
    calc.equals();
    expect(calc.display, '20');
  });

  test('decimal input', () {
    calc.inputDecimal();
    type('5');
    expect(calc.display, '0.5');
    calc.setOperator('+');
    calc.inputDecimal();
    type('5');
    calc.equals();
    expect(calc.display, '1');
  });

  test('clear resets everything', () {
    type('99');
    calc.setOperator('+');
    type('1');
    calc.clear();
    expect(calc.display, '0');
    expect(calc.op, isNull);
    calc.equals();
    expect(calc.display, '0');
  });

  test('display length is capped', () {
    type('123456789012345');
    expect(calc.display.length, lessThanOrEqualTo(11));
  });

  test('format keeps integers clean', () {
    expect(CalculatorEngine.format(42.0), '42');
    expect(CalculatorEngine.format(2.5), '2.5');
    expect(CalculatorEngine.format(double.nan), 'Error');
    expect(CalculatorEngine.format(double.infinity), 'Error');
  });
}
