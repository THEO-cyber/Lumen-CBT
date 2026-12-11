import 'package:flutter/material.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// Opens [BasicCalculator] in a small modal dialog, for use from within a
/// locked-down screen (e.g. exam delivery) where the student must stay on
/// the page: the dialog is drawn on top of it, never a separate window or
/// route.
Future<void> showBasicCalculatorDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LumenRadius.lg)),
      child: Padding(
        padding: const EdgeInsets.all(LumenSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.calculate_outlined, color: LumenColors.primary),
                const SizedBox(width: LumenSpacing.xs),
                Text(l10n.calculatorTitle, style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.calculatorCloseButton,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: LumenSpacing.sm),
            const BasicCalculator(),
          ],
        ),
      ),
    ),
  );
}

/// A plain, non-scientific calculator (digits, +, -, x, /, %, sign toggle)
/// for students to work out rough figures during an exam without leaving
/// the exam page. Deliberately has no memory/history and no scientific
/// functions - it is scratch-pad arithmetic, not a tool that could itself
/// answer a question.
class BasicCalculator extends StatefulWidget {
  const BasicCalculator({super.key});

  @override
  State<BasicCalculator> createState() => _BasicCalculatorState();
}

enum _Op { add, subtract, multiply, divide }

class _BasicCalculatorState extends State<BasicCalculator> {
  String _display = '0';
  double? _accumulator;
  _Op? _pendingOp;
  bool _startFresh = true;

  void _inputDigit(String digit) {
    setState(() {
      if (_startFresh || _display == '0') {
        _display = digit;
        _startFresh = false;
      } else {
        _display += digit;
      }
    });
  }

  void _inputDot() {
    setState(() {
      if (_startFresh) {
        _display = '0.';
        _startFresh = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _accumulator = null;
      _pendingOp = null;
      _startFresh = true;
    });
  }

  void _backspace() {
    setState(() {
      if (_startFresh || _display.length <= 1) {
        _display = '0';
        _startFresh = true;
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  void _toggleSign() {
    setState(() {
      if (_display != '0') {
        _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
      }
    });
  }

  void _percent() {
    setState(() {
      final value = double.tryParse(_display) ?? 0;
      _display = _formatResult(value / 100);
      _startFresh = true;
    });
  }

  double _apply(_Op op, double a, double b) => switch (op) {
        _Op.add => a + b,
        _Op.subtract => a - b,
        _Op.multiply => a * b,
        _Op.divide => b == 0 ? double.nan : a / b,
      };

  String _formatResult(double value) {
    if (value.isNaN) return 'Error';
    if (value.truncateToDouble() == value && value.abs() < 1e15) {
      return value.toStringAsFixed(0);
    }
    return value.toString();
  }

  void _chooseOp(_Op op) {
    setState(() {
      final current = double.tryParse(_display) ?? 0;
      if (_pendingOp != null && !_startFresh) {
        _accumulator = _apply(_pendingOp!, _accumulator ?? 0, current);
        _display = _formatResult(_accumulator!);
      } else {
        _accumulator = current;
      }
      _pendingOp = op;
      _startFresh = true;
    });
  }

  void _equals() {
    setState(() {
      if (_pendingOp == null) return;
      final current = double.tryParse(_display) ?? 0;
      final result = _apply(_pendingOp!, _accumulator ?? 0, current);
      _display = _formatResult(result);
      _accumulator = null;
      _pendingOp = null;
      _startFresh = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm, vertical: LumenSpacing.sm),
            decoration: BoxDecoration(
              color: LumenColors.background,
              borderRadius: BorderRadius.circular(LumenRadius.sm),
              border: Border.all(color: LumenColors.border),
            ),
            alignment: Alignment.centerRight,
            child: Text(
              _display,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: LumenSpacing.sm),
          _row(['C', '%', '⌫', '÷']),
          _row(['7', '8', '9', '×']),
          _row(['4', '5', '6', '-']),
          _row(['1', '2', '3', '+']),
          _row(['±', '0', '.', '=']),
        ],
      ),
    );
  }

  Widget _row(List<String> keys) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [for (final key in keys) Expanded(child: _key(key))],
        ),
      );

  Widget _key(String label) {
    final isOperator = {'÷', '×', '-', '+', '='}.contains(label);
    final isFunction = {'C', '%', '⌫', '±'}.contains(label);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: AspectRatio(
        aspectRatio: 1.3,
        child: Material(
          color: isOperator
              ? LumenColors.primary
              : isFunction
                  ? LumenColors.background
                  : LumenColors.surface,
          borderRadius: BorderRadius.circular(LumenRadius.sm),
          child: InkWell(
            borderRadius: BorderRadius.circular(LumenRadius.sm),
            onTap: () => _onKeyTap(label),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isOperator ? LumenColors.onPrimary : LumenColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onKeyTap(String label) {
    switch (label) {
      case 'C':
        _clear();
      case '⌫':
        _backspace();
      case '±':
        _toggleSign();
      case '%':
        _percent();
      case '.':
        _inputDot();
      case '+':
        _chooseOp(_Op.add);
      case '-':
        _chooseOp(_Op.subtract);
      case '×':
        _chooseOp(_Op.multiply);
      case '÷':
        _chooseOp(_Op.divide);
      case '=':
        _equals();
      default:
        _inputDigit(label);
    }
  }
}
