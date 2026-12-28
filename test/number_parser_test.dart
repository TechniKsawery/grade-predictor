import 'package:flutter_test/flutter_test.dart';
import 'package:gradepredictor/utils/number_parser.dart';

void main() {
  test('accepts a decimal comma as well as a dot', () {
    expect(parseDecimal('4,5'), 4.5);
    expect(parseDecimal('4.5'), 4.5);
    expect(parseDecimal(' 1,5 '), 1.5);
  });

  test('rejects text that is not a number', () {
    expect(parseDecimal(''), isNull);
    expect(parseDecimal('abc'), isNull);
    expect(parseDecimal('1,5,5'), isNull);
  });
}
