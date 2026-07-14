import 'package:flutter/material.dart';
import '../app_theme.dart';

class CalculatorTab extends StatefulWidget {
  const CalculatorTab({super.key});

  @override
  State<CalculatorTab> createState() => _CalculatorTabState();
}

class _CalculatorTabState extends State<CalculatorTab> {
  String _display = '0';
  String _expression = '';
  double _firstOperand = 0;
  String _operator = '';
  bool _waitingForSecond = false;
  bool _justCalculated = false;

  void _onDigit(String digit) {
    setState(() {
      if (_waitingForSecond || _justCalculated) {
        _display = digit;
        _waitingForSecond = false;
        _justCalculated = false;
      } else {
        if (_display == '0') {
          _display = digit;
        } else {
          if (_display.length < 12) _display += digit;
        }
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_waitingForSecond || _justCalculated) {
        _display = '0.';
        _waitingForSecond = false;
        _justCalculated = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _onOperator(String op) {
    setState(() {
      _firstOperand = double.tryParse(_display) ?? 0;
      _operator = op;
      _expression = '$_display $op';
      _waitingForSecond = true;
      _justCalculated = false;
    });
  }

  void _onEquals() {
    if (_operator.isEmpty) return;
    final second = double.tryParse(_display) ?? 0;
    double result = 0;
    switch (_operator) {
      case '+':
        result = _firstOperand + second;
        break;
      case '-':
        result = _firstOperand - second;
        break;
      case '×':
        result = _firstOperand * second;
        break;
      case '÷':
        result = second != 0 ? _firstOperand / second : 0;
        break;
    }
    setState(() {
      _expression = '$_expression $_display =';
      _display = _formatResult(result);
      _operator = '';
      _justCalculated = true;
    });
  }

  String _formatResult(double result) {
    if (result == result.truncateToDouble()) {
      return result.toInt().toString();
    }
    String s = result.toStringAsFixed(2);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _expression = '';
      _firstOperand = 0;
      _operator = '';
      _waitingForSecond = false;
      _justCalculated = false;
    });
  }

  void _onBackspace() {
    setState(() {
      if (_display.length <= 1 || _display == '0') {
        _display = '0';
      } else {
        _display = _display.substring(0, _display.length - 1);
        if (_display == '-') _display = '0';
      }
    });
  }

  void _onPlusMinus() {
    setState(() {
      if (_display != '0') {
        if (_display.startsWith('-')) {
          _display = _display.substring(1);
        } else {
          _display = '-$_display';
        }
      }
    });
  }

  void _onPercent() {
    setState(() {
      final val = double.tryParse(_display) ?? 0;
      _display = _formatResult(val / 100);
    });
  }

  Widget _buildButton(String label, VoidCallback onTap,
      {Color bgColor = const Color(0xFF3A3A3C),
      Color textColor = Colors.white,
      bool isActive = false}) {
    final Color bg = isActive && bgColor == AppTheme.primary
        ? Colors.white
        : bgColor;
    final Color fg = isActive && bgColor == AppTheme.primary
        ? AppTheme.primary
        : textColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w400,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<Widget> buttons) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Column(
        children: [
          // Display area
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              color: const Color(0xFF1A1A1A),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_expression.isNotEmpty)
                    Text(
                      _expression,
                      style: const TextStyle(
                          fontSize: 20, color: Colors.white54),
                      textAlign: TextAlign.right,
                    ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                        letterSpacing: -2,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Button grid
          Expanded(
            flex: 5,
            child: Container(
              color: const Color(0xFF2A2A2A),
              child: Column(
                children: [
                  _buildRow([
                    _buildButton('AC', _onClear,
                        bgColor: const Color(0xFF636366)),
                    _buildButton('+/-', _onPlusMinus,
                        bgColor: const Color(0xFF636366)),
                    _buildButton('%', _onPercent,
                        bgColor: const Color(0xFF636366)),
                    _buildButton('÷', () => _onOperator('÷'),
                        bgColor: AppTheme.primary,
                        isActive: _operator == '÷'),
                  ]),
                  _buildRow([
                    _buildButton('7', () => _onDigit('7')),
                    _buildButton('8', () => _onDigit('8')),
                    _buildButton('9', () => _onDigit('9')),
                    _buildButton('×', () => _onOperator('×'),
                        bgColor: AppTheme.primary,
                        isActive: _operator == '×'),
                  ]),
                  _buildRow([
                    _buildButton('4', () => _onDigit('4')),
                    _buildButton('5', () => _onDigit('5')),
                    _buildButton('6', () => _onDigit('6')),
                    _buildButton('-', () => _onOperator('-'),
                        bgColor: AppTheme.primary,
                        isActive: _operator == '-'),
                  ]),
                  _buildRow([
                    _buildButton('1', () => _onDigit('1')),
                    _buildButton('2', () => _onDigit('2')),
                    _buildButton('3', () => _onDigit('3')),
                    _buildButton('+', () => _onOperator('+'),
                        bgColor: AppTheme.primary,
                        isActive: _operator == '+'),
                  ]),
                  _buildRow([
                    _buildButton('0', () => _onDigit('0')),
                    _buildButton('.', _onDecimal),
                    _buildButton('⌫', _onBackspace,
                        bgColor: const Color(0xFF636366)),
                    _buildButton('=', _onEquals,
                        bgColor: AppTheme.accent),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}