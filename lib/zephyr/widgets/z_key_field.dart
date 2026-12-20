import 'package:flutter/services.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/activation/license_key_formatter.dart';
import 'package:material_ui/material_ui.dart';

class ZKeyField extends StatelessWidget {
  const ZKeyField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.onChanged,
    required this.onSubmitted,
    this.hasError = false,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError ? ZColors.error : ZColors.accent;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      inputFormatters: const [LicenseKeyTextInputFormatter()],
      maxLines: 1,
      style: const TextStyle(
        fontFamily: 'Sora',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        fontFeatures: [FontFeature.tabularFigures()],
        color: ZColors.text,
      ),
      cursorColor: borderColor,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 22,
          fontWeight: FontWeight.w500,
          letterSpacing: 1,
          color: Color(0x739FB2D6),
        ),
        filled: true,
        fillColor: ZColors.surfaceGlass,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor.withValues(alpha: 0.7), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ZColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ZColors.error, width: 1.5),
        ),
      ),
    );
  }
}
