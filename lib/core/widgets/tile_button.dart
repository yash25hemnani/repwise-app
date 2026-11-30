import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';

// Full-width button drawn as a tile. Inked is the main action
class TileButton extends StatelessWidget {
  const TileButton({
    super.key,
    required this.label,
    required this.onTap,
    this.inked = false,
    this.loading = false,
    this.loadingLabel,
    this.leading,
  });

  final String label;
  final VoidCallback onTap;
  final bool inked;
  final bool loading;

  // Shown in place of the label while loading
  final String? loadingLabel;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = inked ? c.onInk : c.ink;
    final text = loading ? loadingLabel ?? label : label;

    return AppTile(
      inked: inked,
      onTap: onTap,
      semanticLabel: text,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppTheme.tileText(
                    16,
                    color: color,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
