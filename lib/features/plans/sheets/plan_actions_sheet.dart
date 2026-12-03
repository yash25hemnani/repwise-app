import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/sheet_row.dart';
import 'package:repwise/features/plans/models/plan_model.dart';

enum PlanAction { setActive, rename, duplicate, delete }

// What can be done with a plan. Pops the choice, or null when dismissed
class PlanActionsSheet extends StatelessWidget {
  const PlanActionsSheet({
    super.key,
    required this.plan,
    required this.isCurrent,
  });

  final PlanModel plan;

  // The current plan is already in use and can't be deleted
  final bool isCurrent;

  static Future<PlanAction?> show(
    BuildContext context, {
    required PlanModel plan,
    required bool isCurrent,
  }) {
    return showModalBottomSheet<PlanAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PlanActionsSheet(plan: plan, isCurrent: isCurrent),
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
                plan.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.tileText(
                  20,
                  color: c.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            if (!isCurrent)
              _row(
                context,
                PlanAction.setActive,
                Icons.check_rounded,
                'Use this plan',
              ),
            _row(context, PlanAction.rename, Icons.edit_outlined, 'Rename'),
            _row(
              context,
              PlanAction.duplicate,
              Icons.copy_rounded,
              'Duplicate',
            ),
            if (!isCurrent)
              _row(
                context,
                PlanAction.delete,
                Icons.delete_outline_rounded,
                'Delete',
                color: c.redText,
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    PlanAction action,
    IconData icon,
    String label, {
    Color? color,
  }) {
    return SheetRow(
      icon: icon,
      label: label,
      color: color,
      onTap: () => Navigator.pop(context, action),
    );
  }
}
