import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/sheet_row.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_model.dart';

// Asks which day to copy a day to. Pops the day, or null when dismissed
class CopyDaySheet extends StatelessWidget {
  const CopyDaySheet({super.key, required this.plan, required this.from});

  final PlanModel plan;
  final PlanWeekday from;

  static Future<PlanWeekday?> show(
    BuildContext context, {
    required PlanModel plan,
    required PlanWeekday from,
  }) {
    return showModalBottomSheet<PlanWeekday>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => CopyDaySheet(plan: plan, from: from),
    );
  }

  String _detail(PlanDayModel day) {
    if (day.isRest) return 'Rest day';
    final title = day.title.trim();
    final name = title.isEmpty
        ? countLabel(day.exercises.length, 'exercise')
        : title;
    return 'Replaces $name';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Copy ${from.label} to',
                style: AppTheme.tileText(
                  20,
                  color: c.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            for (final d in PlanWeekday.values)
              if (d != from)
                SheetRow(
                  label: d.label,
                  detail: _detail(plan.day(d)),
                  onTap: () => Navigator.pop(context, d),
                ),
          ],
        ),
      ),
    );
  }
}
