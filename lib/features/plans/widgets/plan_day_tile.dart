import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_exercise_model.dart';
import 'package:repwise/features/plans/widgets/plan_exercise_row.dart';
import 'package:repwise/features/plans/widgets/plan_menu_button.dart';

// One day of a plan as a tile of slivers, so the page scrolls while an
// exercise is dragged
class PlanDayTile extends StatelessWidget {
  const PlanDayTile({
    super.key,
    required this.weekday,
    required this.day,
    required this.onMenu,
    required this.onExerciseTap,
    required this.onReorder,
    required this.onAdd,
  });

  final PlanWeekday weekday;
  final PlanDayModel day;
  final VoidCallback onMenu;
  final ValueChanged<PlanExerciseModel> onExerciseTap;
  final ValueChanged<List<PlanExerciseModel>> onReorder;
  final VoidCallback onAdd;

  void _reorder(int from, int to) {
    // The target is counted before the dragged exercise leaves its place
    final index = to > from ? to - 1 : to;
    if (index == from) return;

    final exercises = [...day.exercises];
    exercises.insert(index, exercises.removeAt(from));
    onReorder(exercises);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppTile.defaultRadius),
        border: Border.all(color: c.ink, width: AppTile.line),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            offset: const Offset(0, 3),
            blurRadius: 2,
          ),
        ],
      ),
      // Keeps ripples off the outline
      sliver: SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppTile.line),
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(child: _header(c)),
            SliverReorderableList(
              itemCount: day.exercises.length,
              itemBuilder: (context, i) {
                final exercise = day.exercises[i];

                return ReorderableDelayedDragStartListener(
                  key: ValueKey(exercise.id),
                  index: i,
                  child: PlanExerciseRow(
                    exercise: exercise,
                    onTap: () => onExerciseTap(exercise),
                  ),
                );
              },
              proxyDecorator: (child, _, _) => _dragged(c, child),
              onReorderStart: (_) => HapticFeedback.mediumImpact(),
              onReorder: _reorder,
            ),
            SliverToBoxAdapter(child: _footer(c)),
          ],
        ),
      ),
    );
  }

  Widget _header(AppColors c) {
    final title = day.title.trim();
    final name = title.isEmpty
        ? countLabel(day.exercises.length, 'exercise')
        : title;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      weekday.label,
                      style: AppTheme.tileText(
                        25,
                        color: c.ink,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    day.isRest
                        ? 'Rest day'
                        : '$name, ${countLabel(day.setCount, 'set')}',
                    style: AppTheme.tileText(14, color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          // Nothing to rename, copy or clear on a rest day
          if (!day.isRest)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: PlanMenuButton(
                name: weekday.label,
                color: c.ink,
                onTap: onMenu,
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (day.isRest) ...[
            Text(
              'Add an exercise to train on ${weekday.label}s.',
              style: AppTheme.tileText(16, color: c.ink),
            ),
            const SizedBox(height: 16),
          ],
          TileButton(label: 'Add exercise', inked: true, onTap: onAdd),
        ],
      ),
    );
  }

  // A row lifted off the tile
  Widget _dragged(AppColors c, Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.ink, width: AppTile.line),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            offset: const Offset(0, 3),
            blurRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}
