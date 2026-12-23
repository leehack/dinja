import 'package:dinja/dinja.dart';
import 'package:test/test.dart';

void main() {
  // Rendered with llama.cpp v1.2.0 (7b923e60).
  for (final (expression, output) in [
    ('7.0 // 2', '3.0'),
    ('(7.0 // 2)|tojson', '3.0'),
    ('7 // -2.0', '-4.0'),
    ('-7 // 2', '-4'),
    ('7 // -2', '-4'),
    ('0 // -1', '0'),
    ('-0.0 // 2', '-0.0'),
    ('1 // 0.0', 'inf'),
    ('1 // -0.0', '-inf'),
    ('0.0 // 0', 'nan'),
    ('7 % -3', '-2'),
    ('6 % -3', '0'),
    ('-7 % 3', '2'),
    ('7 % -3.0', '-2.0'),
    ('-7.0 % 3', '2.0'),
    ('6.0 % -3', '-0.0'),
    ('-6.0 % 3', '0.0'),
    ('1 % 0.0', 'nan'),
    ('1.0 is eq 1', 'True'),
    ('1 is equalto 1.0', 'True'),
    ('1.0 is ne 1', 'False'),
    ('-0.0 is eq 0', 'True'),
    ('2.0 is gt 1', 'True'),
    ('1 is gt 1', 'False'),
    ('1 is ge 1.0', 'True'),
    ('1 is lt 2.0', 'True'),
    ('1 is lt 1', 'False'),
    ("'b' is gt 'a'", 'True'),
    ("'5' is gt 10", 'True'),
    ('1 is ge true', 'False'),
    ("10.0 is lt '2'", 'True'),
    ("'2' is greaterthan 10.0", 'True'),
    ('-0.0 < 0', 'False'),
    ('-0.0 >= 0', 'True'),
    ("'nan'|float > 0", 'False'),
    ("'nan'|float is eq ('nan'|float)", 'False'),
    ("'nan'|float is ne ('nan'|float)", 'True'),
    ("'inf'|float", 'inf'),
    ("' -INF '|float", '-inf'),
    ("'+infinity'|float", 'inf'),
    ("'nan'|float", 'nan'),
    ("'-NaN'|float|tojson", 'NaN'),
    ("'invalid'|float(1.5)", '1.5'),
    ('-0.0|abs', '-0.0'),
    ('-2.5|abs', '2.5'),
  ]) {
    test(expression, () {
      expect(Template('{{ $expression }}').render(), output);
    });
  }

  for (final (expression, message) in [
    ('1 // 0', 'integer division by zero'),
    ('1 % 0', 'integer modulo by zero'),
  ]) {
    test(expression, () {
      expect(
        () => Template('{{ $expression }}').render(),
        throwsA(predicate((error) => error.toString().contains(message))),
      );
    });
  }

  test('floor division of a host integer zero', () {
    expect(Template('{{ value // -1 }}').render({'value': 0}), '0');
  });

  // Preserve dinja's boolean behavior for existing templates.
  for (final (expression, output) in [
    ('true is gt false', 'True'),
    ('true is ge true', 'True'),
    ("[true, false]|select('gt', false)|list", '[True]'),
    ('true // 2', '0'),
    ('2.0 // true', '2'),
    ('true % -2', '1.0'),
    ('true % -1', '0.0'),
    ('2 % false', 'nan'),
  ]) {
    test(expression, () {
      expect(Template('{{ $expression }}').render(), output);
    });
  }

  test('integer operands outside JavaScript safe integer range', () {
    expect(
      Template('{{ 9007199254740993 // 3 }}').render(),
      '3002399751580331',
    );
    expect(Template('{{ 9007199254740993 % 3 }}').render(), '0');
    expect(
      Template(
        '{{ value // -1 }}',
      ).render({'value': int.parse('-9223372036854775808')}),
      '-9223372036854775808',
    );
  }, testOn: 'vm');
}
