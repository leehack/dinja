import 'package:dinja/dinja.dart';
import 'package:test/test.dart';

void main() {
  test('keeps booleans, integers and floats distinct in both directions', () {
    for (final (left, right) in [
      ('1', 'true'),
      ('0', 'false'),
      ('1.0', 'true'),
      ('0.0', 'false'),
      ('1', '1.0'),
      ('0', '0.0'),
    ]) {
      expect(
        Template(
          '{{ $left is sameas($right) }}|{{ $right is sameas($left) }}',
        ).render({}),
        'False|False',
        reason: '$left and $right',
      );
    }
  });

  test('preserves existing same-type comparisons', () {
    for (final expression in [
      'true is sameas true',
      '1 is sameas 1',
      '1.0 is sameas 1.0',
      'none is sameas none',
      "'a' is sameas 'a'",
      '[1] is sameas [1]',
      "{'a': 1} is sameas {'a': 1}",
    ]) {
      expect(
        Template('{{ $expression }}').render({}),
        'True',
        reason: expression,
      );
    }
    expect(Template('{{ true is sameas false }}').render({}), 'False');
  });

  test('preserves numeric fields in an IFM-K2-Horizon tool schema', () {
    final template = Template('''
{%- macro render_python_repr(value) -%}
{%- if value is sameas true -%}
True
{%- elif value is sameas false -%}
False
{%- else -%}
{{- value -}}
{%- endif -%}
{%- endmacro -%}
{% for key, value in parameters.properties.count | items -%}
{{ key }}: {{ render_python_repr(value) }}
{% endfor -%}
''');
    expect(
      template.render({
        'parameters': {
          'properties': {
            'count': {
              'minimum': 1,
              'maximum': 0,
              'default': const JinjaFloat(1.0),
            },
          },
        },
      }),
      'minimum: 1\nmaximum: 0\ndefault: 1.0\n',
    );
  });
}
