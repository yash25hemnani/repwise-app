import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/page_snack_bar.dart';
import 'package:repwise/features/auth/providers/auth_provider.dart';
import 'package:repwise/features/plans/models/plan_model.dart';
import 'package:repwise/features/plans/providers/plan_provider.dart';
import 'package:repwise/features/plans/sheets/plan_actions_sheet.dart';
import 'package:repwise/features/plans/sheets/plan_name_sheet.dart';

// Plan writes and menu actions, shared by the plan pages
class PlanActionsService {
  const PlanActionsService._();

  // Writes queue offline and only finish once synced, so feedback shows
  // straight away and only a failure comes back later
  static void write(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(String uid) write, {
    String? done,
    Future<void> Function(String uid)? undo,
  }) {
    final uid = ref.read(currentUidProvider).value;
    if (uid == null) return;

    final messenger = ScaffoldMessenger.of(context);

    // Not catchError, which fails on writes that return an id
    void save(Future<void> Function(String uid) change) {
      change(uid).then<void>(
        (_) {},
        onError: (Object _) {
          messenger.showSnackBar(
            pageSnackBar("Couldn't save that change. Try again."),
          );
        },
      );
    }

    if (done != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          pageSnackBar(
            done,
            // Still works once the page that asked has closed
            action: undo == null
                ? null
                : SnackBarAction(label: 'Undo', onPressed: () => save(undo)),
          ),
        );
    }

    save(write);
  }

  // onDeleted runs once the user confirms, so the plan's own page can
  // close itself
  static Future<void> run(
    BuildContext context,
    WidgetRef ref,
    PlanModel plan,
    PlanAction action, {
    VoidCallback? onDeleted,
  }) async {
    final repo = ref.read(planRepositoryProvider);

    switch (action) {
      case PlanAction.setActive:
        write(
          context,
          ref,
          (uid) => repo.setActivePlan(uid, plan.id),
          done: '${plan.name} is now your current plan',
        );

      case PlanAction.rename:
        final name = await PlanNameSheet.show(
          context,
          title: 'Rename plan',
          action: 'Save',
          initial: plan.name,
        );
        if (name == null || name == plan.name || !context.mounted) return;
        write(context, ref, (uid) => repo.renamePlan(uid, plan.id, name));

      case PlanAction.duplicate:
        write(
          context,
          ref,
          (uid) => repo.duplicatePlan(uid, plan),
          done: 'Made a copy of ${plan.name}',
        );

      case PlanAction.delete:
        final confirmed = await _confirmDelete(context, plan);
        if (!confirmed || !context.mounted) return;
        write(
          context,
          ref,
          (uid) => repo.deletePlan(uid, plan.id),
          done: '${plan.name} deleted',
        );
        onDeleted?.call();
    }
  }

  static Future<bool> _confirmDelete(
    BuildContext context,
    PlanModel plan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final c = context.colors;

        Widget button(String label, Color color, bool result) => TextButton(
          onPressed: () => Navigator.pop(context, result),
          style: TextButton.styleFrom(
            foregroundColor: color,
            textStyle: AppTheme.tileText(
              16,
              color: color,
              weight: FontWeight.w600,
            ),
          ),
          child: Text(label),
        );

        return AlertDialog(
          title: Text(
            'Delete ${plan.name}?',
            style: AppTheme.tileText(20, color: c.ink, weight: FontWeight.w600),
          ),
          content: Text(
            "Its days and exercises are deleted too. This can't be undone.",
            style: AppTheme.tileText(15, color: c.textSecondary),
          ),
          actions: [
            button('Cancel', c.ink, false),
            button('Delete', c.redText, true),
          ],
        );
      },
    );

    return confirmed == true;
  }
}
