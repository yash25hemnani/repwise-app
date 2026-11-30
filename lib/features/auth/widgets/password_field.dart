import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/widgets/segment_digits.dart';
import 'package:repwise/features/auth/widgets/auth_field.dart';

// Password input with a show/hide toggle, and a count when it has a minimum
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.minLength,
    this.validator,
    this.autofillHints,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final int? minLength;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final minLength = widget.minLength;

    return AuthField(
      controller: widget.controller,
      hintText: 'Password',
      icon: Icons.lock_outline_rounded,
      validator: widget.validator,
      obscureText: _obscure,
      autofillHints: widget.autofillHints,
      textInputAction: TextInputAction.done,
      onSubmitted: widget.onSubmitted,
      suffixIcon: Padding(
        // Puts the eye as far in as the icon at the start
        padding: const EdgeInsets.only(right: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (minLength != null)
              _CharacterCount(
                controller: widget.controller,
                minLength: minLength,
              ),
            IconButton(
              tooltip: _obscure ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Characters typed out of the minimum. Turns ink once there are enough
class _CharacterCount extends StatelessWidget {
  const _CharacterCount({required this.controller, required this.minLength});

  final TextEditingController controller;
  final int minLength;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final length = value.text.length;

        return SegmentDigits(
          '$length/$minLength',
          height: 14,
          color: length < minLength ? c.textSecondary : c.ink,
          label: '$length typed, at least $minLength needed',
        );
      },
    );
  }
}
