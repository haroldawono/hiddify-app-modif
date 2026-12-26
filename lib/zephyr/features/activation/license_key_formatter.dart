import 'package:flutter/services.dart';

abstract final class LicenseKeyFormatter {
  static String normalize(String input) {
    final alphanumeric = input.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
    final limited = alphanumeric.length > 12 ? alphanumeric.substring(0, 12) : alphanumeric;
    final groups = <String>[];
    for (var start = 0; start < limited.length; start += 4) {
      final end = start + 4 < limited.length ? start + 4 : limited.length;
      groups.add(limited.substring(start, end));
    }
    return groups.join('-');
  }

  static bool isComplete(String input) => normalize(input).replaceAll('-', '').length == 12;

  static String mask(String input) {
    final normalized = normalize(input).replaceAll('-', '');
    if (normalized.isEmpty) return '';
    final visible = normalized.substring(0, normalized.length < 4 ? normalized.length : 4);
    return '$visible-****-****';
  }
}

class LicenseKeyTextInputFormatter extends TextInputFormatter {
  const LicenseKeyTextInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final normalized = LicenseKeyFormatter.normalize(newValue.text);
    final base = _formattedOffset(newValue.text, newValue.selection.baseOffset, normalized.length);
    final extent = _formattedOffset(newValue.text, newValue.selection.extentOffset, normalized.length);
    return TextEditingValue(
      text: normalized,
      selection: TextSelection(
        baseOffset: base,
        extentOffset: extent,
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
    );
  }

  int _formattedOffset(String input, int oldOffset, int maxFormattedLength) {
    if (oldOffset < 0) return maxFormattedLength;
    final end = oldOffset.clamp(0, input.length).toInt();
    final beforeCaret = input.substring(0, end).replaceAll(RegExp('[^A-Za-z0-9]'), '').length;
    final count = beforeCaret.clamp(0, 12).toInt();
    if (count == 0) return 0;
    final dashes = (count - 1) ~/ 4;
    return (count + dashes).clamp(0, maxFormattedLength).toInt();
  }
}
