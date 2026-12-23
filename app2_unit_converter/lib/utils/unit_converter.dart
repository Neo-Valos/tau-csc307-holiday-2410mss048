/// Categories the converter knows about. Adding a category here (plus its
/// unit list below) is all the UI needs to show it as a new option.
enum UnitCategory {
  temperature('Temperature'),
  length('Length'),
  weight('Weight');

  const UnitCategory(this.label);

  final String label;

  List<ConversionUnit> get units => switch (this) {
    UnitCategory.temperature => _temperatureUnits,
    UnitCategory.length => _lengthUnits,
    UnitCategory.weight => _weightUnits,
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

double _centimeterToMeter(double cm) => cm / 100;

double _meterToCentimeter(double m) => m * 100;

double _kilometerToMeter(double km) => km * 1000;

double _meterToKilometer(double m) => m / 1000;

double _footToMeter(double ft) => ft * 0.3048;

double _meterToFoot(double m) => m / 0.3048;

double _inchToMeter(double inch) => inch * 0.0254;

double _meterToInch(double m) => m / 0.0254;

final List<ConversionUnit> _lengthUnits = [
  ConversionUnit(
    name: 'Meter',
    symbol: 'm',
    toBase: _sameValue,
    fromBase: _sameValue,
  ),
  ConversionUnit(
    name: 'Foot',
    symbol: 'ft',
    toBase: _footToMeter,
    fromBase: _meterToFoot,
  ),
  ConversionUnit(
    name: 'Centimeter',
    symbol: 'cm',
    toBase: _centimeterToMeter,
    fromBase: _meterToCentimeter,
  ),
  ConversionUnit(
    name: 'Kilometer',
    symbol: 'km',
    toBase: _kilometerToMeter,
    fromBase: _meterToKilometer,
  ),
  ConversionUnit(
    name: 'Inch',
    symbol: 'in',
    toBase: _inchToMeter,
    fromBase: _meterToInch,
  ),
];

double _gramToKilogram(double g) => g / 1000;

double _kilogramToGram(double kg) => kg * 1000;

double _poundToKilogram(double lb) => lb * 0.45359237;

double _kilogramToPound(double kg) => kg / 0.45359237;

double _ounceToKilogram(double oz) => oz * 0.028349523125;

double _kilogramToOunce(double kg) => kg / 0.028349523125;

final List<ConversionUnit> _weightUnits = [
  ConversionUnit(
    name: 'Kilogram',
    symbol: 'kg',
    toBase: _sameValue,
    fromBase: _sameValue,
  ),
  ConversionUnit(
    name: 'Pound',
    symbol: 'lb',
    toBase: _poundToKilogram,
    fromBase: _kilogramToPound,
  ),
  ConversionUnit(
    name: 'Gram',
    symbol: 'g',
    toBase: _gramToKilogram,
    fromBase: _kilogramToGram,
  ),
  ConversionUnit(
    name: 'Ounce',
    symbol: 'oz',
    toBase: _ounceToKilogram,
    fromBase: _kilogramToOunce,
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
