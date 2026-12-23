/// Categories the converter knows about. Adding a category here (plus its
/// unit list below) is all the UI needs to show it as a new option.
enum UnitCategory {
  temperature('Temperature');

  const UnitCategory(this.label);

  final String label;

  List<ConversionUnit> get units => switch (this) {
    UnitCategory.temperature => _temperatureUnits,
  };
}

/// A unit with two small functions: how to get to the category's base unit
/// and how to come back out again. Temperature uses Celsius as its base;
/// the other categories use metres and kilograms.
class ConversionUnit {
  const ConversionUnit({
    required this.name,
    required this.symbol,
    required this.toBase,
    required this.fromBase,
  });

  final String name;
  final String symbol;
  final double Function(double) toBase;
  final double Function(double) fromBase;

  @override
  bool operator ==(Object other) {
    return other is ConversionUnit &&
        other.name == name &&
        other.symbol == symbol;
  }

  @override
  int get hashCode => Object.hash(name, symbol);

  @override
  String toString() => '$name ($symbol)';
}

double _sameValue(double value) => value;

double _fahrenheitToCelsius(double fahrenheit) => (fahrenheit - 32) * 5 / 9;

double _celsiusToFahrenheit(double celsius) => celsius * 9 / 5 + 32;

double _kelvinToCelsius(double kelvin) => kelvin - 273.15;

double _celsiusToKelvin(double celsius) => celsius + 273.15;

final List<ConversionUnit> _temperatureUnits = [
  ConversionUnit(
    name: 'Celsius',
    symbol: '°C',
    toBase: _sameValue,
    fromBase: _sameValue,
  ),
  ConversionUnit(
    name: 'Fahrenheit',
    symbol: '°F',
    toBase: _fahrenheitToCelsius,
    fromBase: _celsiusToFahrenheit,
  ),
  ConversionUnit(
    name: 'Kelvin',
    symbol: 'K',
    toBase: _kelvinToCelsius,
    fromBase: _celsiusToKelvin,
  ),
];

/// Converts [value] from one unit to another inside [category].
double convertValue({
  required UnitCategory category,
  required ConversionUnit from,
  required ConversionUnit to,
  required double value,
}) {
  final units = category.units;
  if (!units.contains(from) || !units.contains(to)) {
    throw ArgumentError('Both units must belong to ${category.label}.');
  }

  if (from == to) return value;
  return to.fromBase(from.toBase(value));
}

/// Formats a result for display: six decimal places at most, with trailing
/// zeros removed. Very large or tiny values fall back to scientific notation.
String formatNumber(double value) {
  if (!value.isFinite) return '—';
  if (value == 0) return '0';

  final magnitude = value.abs();
  if (magnitude >= 1e9 || magnitude < 1e-6) {
    return value.toStringAsExponential(4);
  }

  var text = value.toStringAsFixed(6);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  text = text.replaceFirst(RegExp(r'\.$'), '');
  return text;
}
