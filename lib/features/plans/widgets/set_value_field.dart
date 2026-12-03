import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';

// A boxed number in a set: reps, kg, minutes or seconds
class SetValueField extends StatelessWidget {
  const SetValueField({
    super.key,
    required this.controller,
    required this.label,
    required this.pattern,
    required this.onChanged,
    this.decimal = false,
  });

  final TextEditingController controller;

  // What screen readers say, e.g. "Set 2, reps"
  final String label;

  // Edits that don't match are refused, so the field never holds junk
  final RegExp pattern;
  final ValueChanged<String> onChanged;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    OutlineInputBorder box({double width = AppTile.line}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c.ink, width: width),
    );

    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          TextInputFormatter.withFunction(
            (old, value) => pattern.hasMatch(value.text) ? value : old,
          ),
        ],
        // Selects the number so typing replaces it
        onTap: () => controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        ),
        onChanged: onChanged,
        style: AppTheme.tileText(18, color: c.ink, weight: FontWeight.w600),
        decoration: InputDecoration(
          isDense: true,
          hintText: '-',
          hintStyle: AppTheme.tileText(18, color: c.textSecondary),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 13,
          ),
          border: box(),
          enabledBorder: box(),
          focusedBorder: box(width: 2.6),
        ),
      ),
    );
  }
}
