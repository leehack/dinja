import 'package:dinja/dinja.dart';
import 'package:test/test.dart';

void main() {
  const pairs = [
    ('true', '1', true),
    ('true', '1.0', true),
    ('false', '0', true),
    ('false', '0.0', true),
    ('false', '-0.0', true),
    ('true', '0', false),
    ('false', '1', false),
    ('true', '2', false),
    ('true', '-1', false),
    ('true', '1.5', false),
    ('false', '0.5', false),
    ('false', '-0.5', false),
    ('true', "('nan' | float)", false),
    ('false', "('inf' | float)", false),
  ];

  for (final (boolean, number, equal) in pairs) {
    for (final (left, right) in [(boolean, number), (number, boolean)]) {
      final isEqual = equal ? 'True' : 'False';
      final isUnequal = equal ? 'False' : 'True';

      test('equality tests compare $left and $right', () {
        for (final (expression, expected) in [
          ('$left is eq($right)', isEqual),
          ('$left is equalto($right)', isEqual),
          ('$left is ne($right)', isUnequal),
          ('$left is not eq($right)', isUnequal),
        ]) {
          expect(
            Template('{{ $expression }}').render(),
            expected,
            reason: expression,
          );
        }
      });

      test('equality consumers compare $left and $right', () {
        final dict = "{$right: 'found'}";
        for (final (expression, expected) in [
          ('$left == $right', isEqual),
          ('$left != $right', isUnequal),
          ('$left in [$right]', isEqual),
          ('$left not in [$right]', isUnequal),
          ('$left is in([$right])', isEqual),
          ('$left in $dict', isEqual),
          ('$dict[$left] is defined', isEqual),
          ('[$left, $right] | unique | length', equal ? '1' : '2'),
          ("[$left] | select('eq', $right) | length", equal ? '1' : '0'),
          ("[$left] | reject('equalto', $right) | length", equal ? '0' : '1'),
          (
            "[{'v': $left}] | selectattr('v', 'eq', $right) | length",
            equal ? '1' : '0',
          ),
          (
            "[{'v': $left}] | rejectattr('v', 'ne', $right) | length",
            equal ? '1' : '0',
          ),
        ]) {
          expect(
            Template('{{ $expression }}').render(),
            expected,
            reason: expression,
          );
        }
      });
    }
  }

  test('string and container equality tests keep their behavior', () {
    expect(Template("{{ true is eq('True') }}").render(), 'True');
    expect(Template('{{ [true] is eq([1]) }}').render(), 'False');
  });
}
