import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/features/plans/models/plan_model.dart';
import 'package:repwise/features/plans/widgets/plan_menu_button.dart';
import 'package:repwise/features/plans/widgets/week_strip.dart';

// A plan that isn't in use, with its totals and week
class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.plan,
    required this.onTap,
    required this.onMenu,
  });

  final PlanModel plan;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final days = plan.trainingDayCount;

    return AppTile(
      onTap: onTap,
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.tileText(
                          19,
                          color: c.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        days == 0
                            ? 'No exercises yet'
                            : '${countLabel(days, 'day')}, '
                                  '${countLabel(plan.setCount, 'set')}',
                        style: AppTheme.tileText(14, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              // Centred on the name
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: PlanMenuButton(
                  name: plan.name,
                  color: c.ink,
                  onTap: onMenu,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: WeekStrip(plan: plan),
          ),
        ],
      ),
    );
  }
}
