import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/segment_digits.dart';
import 'package:repwise/features/exercises/widgets/exercise_thumb.dart';
import 'package:repwise/features/plans/models/plan_exercise_model.dart';

// One exercise of a plan's day, with its targets and set count
class PlanExerciseRow extends StatelessWidget {
  const PlanExerciseRow({
    super.key,
    required this.exercise,
    required this.onTap,
  });

  final PlanExerciseModel exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sets = exercise.sets.length;
    final small = AppTheme.tileText(14, color: c.textSecondary);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                    const SizedBox(height: 2),
                    Text(
                      setsTargets(exercise),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SegmentDigits('$sets', height: 16, color: c.ink, label: '$sets'),
              const SizedBox(width: 7),
              Text(sets == 1 ? 'set' : 'sets', style: small),
            ],
          ),
        ),
      ),
    );
  }
}
