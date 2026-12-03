import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/segment_digits.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_model.dart';
import 'package:repwise/features/plans/widgets/plan_menu_button.dart';
import 'package:repwise/features/plans/widgets/week_strip.dart';

// The plan in use, with today pinned and its training days listed
class CurrentPlanTile extends StatelessWidget {
  const CurrentPlanTile({
    super.key,
    required this.plan,
    required this.onTap,
    required this.onDayTap,
    required this.onMenu,
  });

  final PlanModel plan;
  final VoidCallback onTap;
  final ValueChanged<PlanWeekday> onDayTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppTile(
      onTap: onTap,
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(c),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: WeekStrip(plan: plan, pinToday: true),
          ),
          const SizedBox(height: 10),
          if (plan.trainingDayCount == 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'No exercises yet',
                style: AppTheme.tileText(14, color: c.textSecondary),
              ),
            )
          else
            for (final d in PlanWeekday.values)
              if (!plan.day(d).isRest) _day(c, d, plan.day(d)),
        ],
      ),
    );
  }

  Widget _header(AppColors c) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 14, top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tileText(
                    25,
                    color: c.ink,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Your current plan',
                  style: AppTheme.tileText(14, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        // Centred on the name's first line
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: PlanMenuButton(
            name: plan.name,
            color: c.ink,
            onTap: onMenu,
          ),
        ),
      ],
    );
  }

  Widget _day(AppColors c, PlanWeekday weekday, PlanDayModel day) {
    final title = day.title.trim();
    final sets = day.setCount;
    final small = AppTheme.tileText(14, color: c.textSecondary);

    return InkWell(
      onTap: () => onDayTap(weekday),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 38),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48),
                child: Text(
                  weekday.short,
                  semanticsLabel: weekday.label,
                  style: small,
                ),
              ),
              Expanded(
                child: Text(
                  title.isEmpty
                      ? countLabel(day.exercises.length, 'exercise')
                      : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tileText(16, color: c.ink),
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
