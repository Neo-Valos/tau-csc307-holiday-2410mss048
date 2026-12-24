import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/unit_converter.dart';
import '../widgets/panel.dart';

class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController(text: '1');

  UnitCategory _category = UnitCategory.temperature;
  late ConversionUnit _fromUnit;
  late ConversionUnit _toUnit;
  _ConversionResult? _result;

  // Keeps the typed value and result alive when switching tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fromUnit = _category.units[0];
    _toUnit = _category.units[1];
    _result = _computeResult();
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  String? _validateInput(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return 'Enter a value to convert';

    final value = double.tryParse(text);
    if (value == null || !value.isFinite) {
      return 'That is not a valid number';
    }

    if (_category != UnitCategory.temperature && value < 0) {
      return '${_category.label} cannot be negative';
    }

    if (_category == UnitCategory.temperature) {
      final celsius = _fromUnit.toBase(value);
      if (celsius < -273.15 - 1e-9) {
        return 'That is below absolute zero';
      }
    }

    return null;
  }

  _ConversionResult? _computeResult() {
    if (_validateInput(_valueController.text) != null) return null;

    final value = double.parse(_valueController.text.trim());
    return _ConversionResult(
      input: value,
      output: convertValue(
        category: _category,
        from: _fromUnit,
        to: _toUnit,
        value: value,
      ),
      from: _fromUnit,
      to: _toUnit,
    );
  }

  void _handleInputChanged(String _) {
    setState(() => _result = _computeResult());
  }

  void _handleConvertPressed() {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    setState(() => _result = isValid ? _computeResult() : null);
  }

  void _handleCategoryChanged(Set<UnitCategory> selection) {
    final next = selection.first;
    if (next == _category) return;

    setState(() {
      _category = next;
      _fromUnit = next.units.first;
      _toUnit = next.units[1];
      _result = null;
    });

    // Start fresh when switching category so old errors/values do not linger.
    _formKey.currentState?.reset();
    _valueController.clear();
  }

  void _handleFromChanged(ConversionUnit? unit) {
    if (unit == null) return;
    setState(() {
      _fromUnit = unit;
      _result = _computeResult();
    });
  }

  void _handleToChanged(ConversionUnit? unit) {
    if (unit == null) return;
    setState(() {
      _toUnit = unit;
      _result = _computeResult();
    });
  }

  void _swapUnits() {
    setState(() {
      final previousFrom = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = previousFrom;
      _result = _computeResult();
    });
  }

  Future<void> _copyResult(_ConversionResult result) async {
    final text = '${formatNumber(result.output)} ${result.to.symbol}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Result copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.swap_horiz_rounded,
                            color: colors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Convert anything',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pick a category, enter a value, get the answer.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SegmentedButton<UnitCategory>(
                      key: const Key('categorySelector'),
                      segments: [
                        for (final category in UnitCategory.values)
                          ButtonSegment<UnitCategory>(
                            value: category,
                            label: Text(category.label),
                          ),
                      ],
                      selected: {_category},
                      onSelectionChanged: _handleCategoryChanged,
                      showSelectedIcon: false,
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        ),
                        textStyle: const WidgetStatePropertyAll(
                          TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        side: WidgetStatePropertyAll(
                          BorderSide(color: colors.outlineVariant),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const Key('converterInput'),
                            controller: _valueController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            textInputAction: TextInputAction.done,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: _validateInput,
                            onChanged: _handleInputChanged,
                            onFieldSubmitted: (_) => _handleConvertPressed(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: AppTheme.fieldDecoration(
                              context,
                              label: 'Value',
                              hint: switch (_category) {
                                UnitCategory.temperature => 'e.g. 100',
                                UnitCategory.length => 'e.g. 12',
                                UnitCategory.weight => 'e.g. 5',
                              },
                              icon: Icons.calculate_outlined,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _UnitDropdown(
                                  label: 'From',
                                  value: _fromUnit,
                                  units: _category.units,
                                  onChanged: _handleFromChanged,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Tooltip(
                                  message: 'Swap units',
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: colors.primary.withValues(
                                        alpha: 0.10,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      key: const Key('swapUnits'),
                                      padding: EdgeInsets.zero,
                                      onPressed: _swapUnits,
                                      icon: Icon(
                                        Icons.swap_horiz_rounded,
                                        color: colors.primary,
                                        size: 21,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _UnitDropdown(
                                  label: 'To',
                                  value: _toUnit,
                                  units: _category.units,
                                  onChanged: _handleToChanged,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            key: const Key('convertButton'),
                            onPressed: _handleConvertPressed,
                            icon: const Icon(Icons.bolt_rounded, size: 19),
                            label: const Text('Convert'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _result == null
                    ? const _EmptyResultCard(key: ValueKey('emptyResult'))
                    : _ResultCard(
                        key: const ValueKey('conversionResult'),
                        result: _result!,
                        onCopy: () => _copyResult(_result!),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  final String label;
  final ConversionUnit value;
  final List<ConversionUnit> units;
  final ValueChanged<ConversionUnit?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final roundedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // On narrow phones there is only room for the unit symbol in the
        // closed dropdown, so the full name lives in the menu.
        final showName = constraints.maxWidth >= 170;

        return InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: const Color(0xFFF7F9FD),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 5,
            ),
            border: roundedBorder,
            enabledBorder: roundedBorder,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: colors.primary, width: 1.8),
            ),
            labelStyle: TextStyle(
              color: colors.onSurface.withValues(alpha: 0.62),
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
            floatingLabelStyle: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ConversionUnit>(
              value: value,
              isExpanded: true,
              isDense: true,
              borderRadius: BorderRadius.circular(16),
              icon: Icon(
                Icons.expand_more_rounded,
                color: colors.onSurface.withValues(alpha: 0.55),
              ),
              items: [
                for (final unit in units)
                  DropdownMenuItem<ConversionUnit>(
                    value: unit,
                    child: Text(
                      '${unit.name} (${unit.symbol})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
              selectedItemBuilder: (context) => [
                for (final unit in units)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      showName ? unit.name : unit.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: showName ? 14.5 : 16,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
              ],
              onChanged: onChanged,
            ),
          ),
        );
      },
    );
  }
}

class _ConversionResult {
  const _ConversionResult({
    required this.input,
    required this.output,
    required this.from,
    required this.to,
  });

  final double input;
  final double output;
  final ConversionUnit from;
  final ConversionUnit to;
}

class _EmptyResultCard extends StatelessWidget {
  const _EmptyResultCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              color: colors.secondary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waiting for a number',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Enter a value above and press Convert. Valid numbers also '
                  'update as you type.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.62),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({super.key, required this.result, required this.onCopy});

  final _ConversionResult result;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final outputText = '${formatNumber(result.output)} ${result.to.symbol}';

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2F5C), Color(0xFF2B4C8C), Color(0xFF3A63B0)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2B4C8C).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -58,
            right: -34,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 14, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF8FE3C5),
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'CONVERTED RESULT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Copy result',
                      child: IconButton(
                        onPressed: onCopy,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Semantics(
                  liveRegion: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      outputText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${formatNumber(result.input)} ${result.from.symbol}'
                  '  →  $outputText',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.from.name} to ${result.to.name}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.54),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
