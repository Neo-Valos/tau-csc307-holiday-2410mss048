import 'package:flutter_test/flutter_test.dart';

import 'package:app2_unit_converter/utils/unit_converter.dart';

ConversionUnit _unit(UnitCategory category, String symbol) {
  return category.units.firstWhere((unit) => unit.symbol == symbol);
}

double _convert(UnitCategory category, String from, String to, double value) {
  return convertValue(
    category: category,
    from: _unit(category, from),
    to: _unit(category, to),
    value: value,
  );
}

void main() {
  group('UnitCategory', () {
    test('has the three required categories', () {
      expect(UnitCategory.values.map((category) => category.label), [
        'Temperature',
        'Length',
        'Weight',
      ]);
    });

    test('includes the required units in each category', () {
      String symbols(UnitCategory category) =>
          category.units.map((unit) => unit.symbol).join(',');

      expect(symbols(UnitCategory.temperature), contains('°C'));
      expect(symbols(UnitCategory.temperature), contains('°F'));
      expect(symbols(UnitCategory.length), contains('m'));
      expect(symbols(UnitCategory.length), contains('ft'));
      expect(symbols(UnitCategory.length), contains('cm'));
      expect(symbols(UnitCategory.weight), contains('kg'));
      expect(symbols(UnitCategory.weight), contains('lb'));
    });
  });

  group('temperature conversion', () {
    test('0 °C is 32 °F and 100 °C is 212 °F', () {
      expect(_convert(UnitCategory.temperature, '°C', '°F', 0), 32);
      expect(_convert(UnitCategory.temperature, '°C', '°F', 100), 212);
    });

    test('-40 is the same in Celsius and Fahrenheit', () {
      expect(
        _convert(UnitCategory.temperature, '°C', '°F', -40),
        closeTo(-40, 1e-9),
      );
    });

    test('Fahrenheit converts back to Celsius', () {
      expect(
        _convert(UnitCategory.temperature, '°F', '°C', 212),
        closeTo(100, 1e-9),
      );
    });

    test('Celsius and Kelvin convert both ways', () {
      expect(
        _convert(UnitCategory.temperature, '°C', 'K', 0),
        closeTo(273.15, 1e-9),
      );
      expect(
        _convert(UnitCategory.temperature, 'K', '°C', 273.15),
        closeTo(0, 1e-9),
      );
    });

    test('absolute zero in Kelvin is -459.67 °F', () {
      expect(
        _convert(UnitCategory.temperature, 'K', '°F', 0),
        closeTo(-459.67, 1e-9),
      );
    });

    test('same unit returns the original value', () {
      expect(_convert(UnitCategory.temperature, '°C', '°C', 36.6), 36.6);
    });
  });

  group('length conversion', () {
    test('metres and feet convert both ways', () {
      expect(
        _convert(UnitCategory.length, 'm', 'ft', 1),
        closeTo(3.280839895, 1e-9),
      );
      expect(
        _convert(UnitCategory.length, 'ft', 'm', 1),
        closeTo(0.3048, 1e-12),
      );
    });

    test('metres and centimetres convert both ways', () {
      expect(_convert(UnitCategory.length, 'm', 'cm', 1.5), closeTo(150, 1e-9));
      expect(
        _convert(UnitCategory.length, 'cm', 'm', 250),
        closeTo(2.5, 1e-12),
      );
    });

    test('kilometres, inches and centimetres agree', () {
      expect(_convert(UnitCategory.length, 'km', 'm', 2), 2000);
      expect(
        _convert(UnitCategory.length, 'in', 'cm', 1),
        closeTo(2.54, 1e-12),
      );
    });
  });

  group('weight conversion', () {
    test('kilograms and pounds convert both ways', () {
      expect(
        _convert(UnitCategory.weight, 'kg', 'lb', 1),
        closeTo(2.2046226218, 1e-9),
      );
      expect(
        _convert(UnitCategory.weight, 'lb', 'kg', 1),
        closeTo(0.45359237, 1e-12),
      );
    });

    test('kilograms and grams convert both ways', () {
      expect(
        _convert(UnitCategory.weight, 'kg', 'g', 2.5),
        closeTo(2500, 1e-9),
      );
      expect(
        _convert(UnitCategory.weight, 'g', 'kg', 500),
        closeTo(0.5, 1e-12),
      );
    });

    test('ounces convert to grams', () {
      expect(
        _convert(UnitCategory.weight, 'oz', 'g', 1),
        closeTo(28.349523125, 1e-9),
      );
    });
  });

  test('using a unit from another category throws ArgumentError', () {
    final metre = _unit(UnitCategory.length, 'm');
    final celsius = _unit(UnitCategory.temperature, '°C');

    expect(
      () => convertValue(
        category: UnitCategory.temperature,
        from: metre,
        to: celsius,
        value: 1,
      ),
      throwsArgumentError,
    );
  });

  group('formatNumber', () {
    test('drops unnecessary trailing zeros', () {
      expect(formatNumber(212.0), '212');
      expect(formatNumber(2.50), '2.5');
      expect(formatNumber(3.280839895), '3.28084');
      expect(formatNumber(0), '0');
      expect(formatNumber(-0.0), '0');
    });

    test('uses scientific notation for huge and tiny values', () {
      expect(formatNumber(1.5e12), '1.5000e+12');
      expect(formatNumber(0.0000002), '2.0000e-7');
    });

    test('shows a dash for non-finite values', () {
      expect(formatNumber(double.nan), '—');
      expect(formatNumber(double.infinity), '—');
    });
  });
}
