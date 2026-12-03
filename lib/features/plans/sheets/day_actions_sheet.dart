import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/sheet_row.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';

enum DayAction { rename, copy, clear }

// What can be done with a training day. Pops the choice, or null when
// dismissed
class DayActionsSheet extends StatelessWidget {
  const DayActionsSheet({super.key, required this.weekday});

  final PlanWeekday weekday;

  static Future<DayAction?> show(
    BuildContext context, {
    required PlanWeekday weekday,
  }) {
    return showModalBottomSheet<DayAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DayActionsSheet(weekday: weekday),
    );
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
                weekday.label,
                style: AppTheme.tileText(
                  20,
                  color: c.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            SheetRow(
              icon: Icons.edit_outlined,
              label: 'Rename day',
              onTap: () => Navigator.pop(context, DayAction.rename),
            ),
            SheetRow(
              icon: Icons.copy_rounded,
              label: 'Copy to another day',
              onTap: () => Navigator.pop(context, DayAction.copy),
            ),
            SheetRow(
              icon: Icons.delete_outline_rounded,
              label: 'Clear day',
              color: c.redText,
              onTap: () => Navigator.pop(context, DayAction.clear),
            ),
          ],
        ),
      ),
    );
  }
}
