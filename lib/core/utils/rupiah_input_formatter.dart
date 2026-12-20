import 'package:flutter/services.dart';

import 'formatters.dart';

/// Groups whole rupiah amounts without moving the cursor to the end on edits.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  static String _digits(String value) =>
      value.replaceAll(RegExp(r'[^0-9]'), '');

  static double? parse(String? value) =>
      double.tryParse((value ?? '').replaceAll('.', ''));

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    final digits = _digits(newValue.text);
    final grouped = CurrencyFormatter.groupDigits(digits);
    int position(int offset) {
      if (offset < 0 || offset >= newValue.text.length) return grouped.length;
      final before = _digits(newValue.text.substring(0, offset)).length;
      if (before == 0) return 0;
      final after = digits.length - before;
      return grouped.length - after - after ~/ 3;
    }

    return TextEditingValue(
      text: grouped,
      selection: TextSelection(
        baseOffset: position(newValue.selection.baseOffset),
        extentOffset: position(newValue.selection.extentOffset),
      ),
    );
  }
}
