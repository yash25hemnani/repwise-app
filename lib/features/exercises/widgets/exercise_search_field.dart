import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';

// Boxed search field with a clear button once something's typed
class ExerciseSearchField extends StatelessWidget {
  const ExerciseSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  static const _radius = 22.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    OutlineInputBorder box(double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radius),
      borderSide: BorderSide(color: c.ink, width: width),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      cursorColor: c.ink,
      style: AppTheme.tileText(16, color: c.ink),
      decoration: InputDecoration(
        hintText: 'Search exercises',
        hintStyle: AppTheme.tileText(16, color: c.textSecondary),
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: box(AppTile.line),
        enabledBorder: box(AppTile.line),
        focusedBorder: box(2.6),
        prefixIcon: Icon(Icons.search_rounded, color: c.ink),
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: onClear,
                  tooltip: 'Clear search',
                  color: c.ink,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
      ),
    );
  }
}
