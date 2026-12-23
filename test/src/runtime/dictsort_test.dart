import 'package:dinja/dinja.dart';
import 'package:test/test.dart';

String sortEntries(String dictionary, [String arguments = '']) => Template(
  '{% for key, value in $dictionary | dictsort$arguments %}'
  '{{ key }}={{ value }};{% endfor %}',
).render({});

void main() {
  test('sorts integer keys numerically', () {
    expect(
      sortEntries("{1024: 'a', 512: 'b', 2048: 'c'}"),
      '512=b;1024=a;2048=c;',
    );
  });

  test('sorts float keys numerically', () {
    expect(
      sortEntries("{10.5: 'a', -2.5: 'b', 2.25: 'c'}"),
      '-2.5=b;2.25=c;10.5=a;',
    );
  });

  test('sorts mixed integer and float values numerically', () {
    const dictionary = "{'a': 10, 'b': 2.5, 'c': -1}";
    expect(sortEntries(dictionary, "(by='value')"), 'c=-1;b=2.5;a=10;');
    expect(
      sortEntries(dictionary, "(by='value', reverse=true)"),
      'a=10;b=2.5;c=-1;',
    );
  });

  test('reverse preserves the order of equal numeric values', () {
    expect(
      sortEntries("{'a': 1, 'b': 2, 'c': 1.0}", "(by='value', reverse=true)"),
      'b=2;a=1;c=1.0;',
    );
  });

  test('preserves case options and text ordering for nonnumeric keys', () {
    const strings = "{'a': 1, 'B': 2, 'b': 3, 'A': 4}";
    expect(sortEntries(strings), 'A=4;a=1;B=2;b=3;');
    expect(sortEntries(strings, '(case_sensitive=true)'), 'A=4;B=2;a=1;b=3;');
    expect(sortEntries("{true: 'a', false: 'b'}"), 'False=b;True=a;');
    expect(sortEntries("{2: 'a', 10: 'b', '15': 'c'}"), '10=b;15=c;2=a;');
  });
}
