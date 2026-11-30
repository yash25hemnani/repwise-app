import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';

// Outlined rounded tile with a short shadow under it. An inked tile is filled
// with ink, so its text takes onInk
class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.padding,
    required this.child,
    this.inked = false,
    this.radius = defaultRadius,
    this.onTap,
    this.semanticLabel,
  });

  static const defaultRadius = 28.0;
  static const line = 1.8;

  // Between tiles, across and down
  static const gap = 12.0;

  final EdgeInsetsGeometry padding;
  final Widget child;
  final bool inked;
  final double radius;
  final VoidCallback? onTap;

  // Replaces what's inside for screen readers and marks the tile as a button
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final borderRadius = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);

    final tile = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            offset: const Offset(0, 3),
            blurRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: inked ? c.ink : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: c.ink, width: line),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );

    if (semanticLabel == null) return tile;

    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: tile,
    );
  }
}
