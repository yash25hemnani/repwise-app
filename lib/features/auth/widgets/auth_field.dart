import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';

// Text input in a box with an ink outline
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscureText = false,
    this.suffixIcon,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final Widget? suffixIcon;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    OutlineInputBorder box(Color color, {double width = AppTile.line}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      obscureText: obscureText,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: AppTheme.tileText(16, color: c.ink),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTheme.tileText(16, color: c.textSecondary),
        errorStyle: AppTheme.tileText(13, color: c.redText),
        errorMaxLines: 2,
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Icon(icon),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 48),
        prefixIconColor: c.textSecondary,
        suffixIcon: suffixIcon,
        suffixIconColor: c.textSecondary,
        border: box(c.ink),
        enabledBorder: box(c.ink),
        focusedBorder: box(c.ink, width: 3),
        errorBorder: box(c.redText),
        focusedErrorBorder: box(c.redText, width: 3),
      ),
    );
  }
}
