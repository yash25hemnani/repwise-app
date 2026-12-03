import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';

// An exercise's picture, or an icon while it loads or when there's none
class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb({super.key, required this.url, this.size = 48});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final url = this.url;
    final icon = Center(
      child: Icon(
        Icons.fitness_center_rounded,
        size: 22,
        color: c.textSecondary,
      ),
    );

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.track,
          borderRadius: BorderRadius.circular(14),
        ),
        child: url == null || url.isEmpty
            ? icon
            : Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                frameBuilder: (_, child, frame, wasLoaded) =>
                    frame == null && !wasLoaded ? icon : child,
                errorBuilder: (_, _, _) => icon,
              ),
      ),
    );
  }
}
