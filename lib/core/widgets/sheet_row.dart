import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';

// One choice in a bottom sheet
class SheetRow extends StatelessWidget {
  const SheetRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.detail,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  // Quieter text at the end of the row
  final String? detail;

  // Ink unless set
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = color ?? c.ink;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 24, color: tint),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Text(label, style: AppTheme.tileText(16, color: tint)),
            ),
            if (detail != null) ...[
              const SizedBox(width: 16),
              Flexible(
                child: Text(
                  detail!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tileText(14, color: c.textSecondary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
