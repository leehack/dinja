import 'package:dinja/dinja.dart';
import 'package:test/test.dart';

void main() {
  group('llama.cpp float formatting', () {
    final finite = <(double, String)>[
      (1.0, '1.0'),
      (-0.0, '-0.0'),
      (0.1, '0.1'),
      (12345.67, '12345.67'),
      (1766412345.0, '1766412345.0'),
      (1e16, '1e+16'),
      (1e15, '1000000000000000.0'),
      (1e-4, '0.0001'),
      (1e-5, '1e-05'),
      (9.999999999999999e-5, '9.999999999999999e-05'),
      (1.0000000000000002e-4, '0.00010000000000000002'),
      (1e-7, '1e-07'),
      (7.205759403792794e16, '7.205759403792794e+16'), // 2^56
      (7.888609052210118e-31, '7.888609052210118e-31'), // 2^-100
      (5e-324, '5e-324'),
      (2.225073858507201e-308, '2.225073858507201e-308'),
      (2.2250738585072014e-308, '2.2250738585072014e-308'),
      (double.maxFinite, '1.7976931348623157e+308'),
    ];

    test('float output and nested JSON use shortest round-trip digits', () {
      final template = Template('{{ x }}|{{ {"n": [x]} | tojson }}');
      for (final (number, expected) in finite) {
        expect(
          template.render({'x': JinjaFloat(number)}),
          '$expected|{"n": [$expected]}',
        );
      }
    });

    for (final (number, plain, json) in [
      ...finite.map((pair) => (pair.$1, pair.$2, pair.$2)),
      (double.nan, 'nan', 'NaN'),
      (double.infinity, 'inf', 'Infinity'),
      (double.negativeInfinity, '-inf', '-Infinity'),
    ]) {
      final template = Template(
        '{{ x | string }}|{{ x | safe }}|{{ str(x) }}|'
        '{{ [x, x] | join(",") }}|{{ [1, 2] | join(x) }}|'
        '{{ "x=" ~ x }}|{{ "x=" + x }}|{{ "{}".format(x) }}|'
        '{{ [x] }}|{{ {x: x} }}|{{ {x: x} | tojson }}',
      );
      test('string conversion and JSON keys for $plain', () {
        expect(
          template.render({'x': JinjaFloat(number)}),
          '$plain|$plain|$plain|$plain,$plain|1${plain}2|'
          'x=$plain|x=$plain|$plain|[$plain]|{$plain: $plain}|{"$json": $json}',
        );
      });
    }

    test('Dart input retains the float type when it can be distinguished', () {
      final template = Template('{{ [x, y, z, t] | tojson }}');
      expect(
        template.render({'x': 1.0, 'y': -0.0, 'z': 12345.67, 't': 1e20}),
        identical(1, 1.0)
            ? '[1, -0.0, 12345.67, 1e+20]'
            : '[1.0, -0.0, 12345.67, 1e+20]',
      );
    });

    test('Jinja float literals and conversion retain their type', () {
      expect(
        Template('{{ [1.0, -0.0, 1 | float, 1] | tojson }}').render(),
        '[1.0, -0.0, 1.0, 1]',
      );
    });
  });
}
