import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/segment_digits.dart';
import 'package:repwise/features/exercises/models/exercise_model.dart';
import 'package:repwise/features/exercises/widgets/exercise_thumb.dart';

// A library exercise in the picker. count is how often the day has it
class ExercisePickRow extends StatelessWidget {
  const ExercisePickRow({
    super.key,
    required this.exercise,
    required this.detail,
    required this.count,
    required this.dayLabel,
    required this.onTap,
    this.borderRadius,
  });

  final ExerciseModel exercise;
  final String detail;
  final int count;
  final String dayLabel;
  final VoidCallback onTap;

  // Keeps the ripple inside the tile's corners on the first and last rows
  final BorderRadius? borderRadius;

  String get _semantics {
    final added = switch (count) {
      0 => '',
      1 => ', on $dayLabel once',
      _ => ', on $dayLabel $count times',
    };
    return '${exercise.name}${detail.isEmpty ? '' : ', $detail'}$added';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Semantics(
      button: true,
      label: _semantics,
      onTapHint: 'add to $dayLabel',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                ExerciseThumb(url: exercise.thumbUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.tileText(
                          16,
                          color: c.ink,
                          weight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      if (detail.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.tileText(14, color: c.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                count == 0 ? _plus(c) : _count(c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _plus(AppColors c) {
    return Container(
      width: 36,
      height: 36,
      decoration: ShapeDecoration(
        shape: CircleBorder(side: BorderSide(color: c.ink, width: AppTile.line)),
      ),
      child: Icon(Icons.add_rounded, size: 22, color: c.ink),
    );
  }

  // Already on the day; tapping adds another
  Widget _count(AppColors c) {
    return Container(
      constraints: const BoxConstraints(minWidth: 36),
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: ShapeDecoration(color: c.ink, shape: const StadiumBorder()),
      child: SegmentDigits('$count', height: 16, color: c.onInk),
    );
  }
}
