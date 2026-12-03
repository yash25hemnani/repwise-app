import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/arc_menu.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_model.dart';
import 'package:repwise/features/plans/providers/plan_provider.dart';
import 'package:repwise/features/plans/screens/plan_screen.dart';
import 'package:repwise/features/plans/services/plan_actions_service.dart';
import 'package:repwise/features/plans/sheets/plan_actions_sheet.dart';
import 'package:repwise/features/plans/sheets/plan_name_sheet.dart';
import 'package:repwise/features/plans/widgets/current_plan_tile.dart';
import 'package:repwise/features/plans/widgets/plan_tile.dart';
import 'package:repwise/features/plans/widgets/plans_menu.dart';
import 'package:repwise/features/plans/widgets/week_strip.dart';

// All the user's plans, with the one in use first
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  // The first plan becomes the current one
  Future<void> _create(
    BuildContext context,
    WidgetRef ref, {
    required bool isFirst,
  }) async {
    final name = await PlanNameSheet.show(
      context,
      title: 'Name your plan',
      action: 'Create plan',
    );
    if (name == null || !context.mounted) return;

    final repo = ref.read(planRepositoryProvider);
    PlanActionsService.write(context, ref, (uid) {
      final id = repo.newPlanId(uid);
      PlanScreen.open(context, id, PlanWeekday.mon);
      return repo.createPlan(
        uid: uid,
        id: id,
        name: name,
        makeActive: isFirst,
      );
    });
  }

  Future<void> _openMenu(
    BuildContext context,
    WidgetRef ref,
    PlanModel plan, {
    required bool isCurrent,
  }) async {
    final action = await PlanActionsSheet.show(
      context,
      plan: plan,
      isCurrent: isCurrent,
    );
    if (action == null || !context.mounted) return;

    await PlanActionsService.run(context, ref, plan, action);
  }

  // At its first training day
  void _openPlan(BuildContext context, PlanModel plan) {
    final day = PlanWeekday.values.firstWhere(
      (d) => !plan.day(d).isRest,
      orElse: () => PlanWeekday.mon,
    );
    PlanScreen.open(context, plan.id, day);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final plansAsync = ref.watch(plansProvider);
    final plans = plansAsync.value;
    final current = ref.watch(activePlanProvider);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, ArcMenu.clearance),
              children: [
                _header(
                  c,
                  // The empty page has its own button
                  onCreate: plans == null || plans.isEmpty
                      ? null
                      : () => _create(context, ref, isFirst: false),
                ),
                const SizedBox(height: 8),
                if (plans == null)
                  plansAsync.hasError ? _error(c, ref) : _loading()
                else if (plans.isEmpty)
                  _empty(
                    c,
                    onCreate: () => _create(context, ref, isFirst: true),
                  )
                else
                  ..._plans(context, ref, plans, current),
              ],
            ),
          ),
          const Positioned.fill(child: PlansMenu()),
        ],
      ),
    );
  }

  Widget _header(AppColors c, {required VoidCallback? onCreate}) {
    return ConstrainedBox(
      // Stays put when the button comes and goes
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              // Lines the text up with what's inside the tiles below
              padding: const EdgeInsets.only(left: 14),
              child: Semantics(
                header: true,
                child: Text(
                  'Plans',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tileText(
                    28,
                    color: c.ink,
                    weight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ),
          if (onCreate != null)
            IconButton(
              onPressed: onCreate,
              tooltip: 'Create plan',
              iconSize: 28,
              color: c.ink,
              icon: const Icon(Icons.add_rounded),
            ),
        ],
      ),
    );
  }

  List<Widget> _plans(
    BuildContext context,
    WidgetRef ref,
    List<PlanModel> plans,
    PlanModel? current,
  ) {
    return [
      if (current == null)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, AppTile.gap),
          child: Text(
            'Choose a plan to use',
            style: AppTheme.tileText(15, color: context.colors.textSecondary),
          ),
        )
      else
        Padding(
          padding: const EdgeInsets.only(bottom: AppTile.gap),
          child: CurrentPlanTile(
            plan: current,
            onTap: () => PlanScreen.open(
              context,
              current.id,
              PlanWeekday.fromDate(DateTime.now()),
            ),
            onDayTap: (day) => PlanScreen.open(context, current.id, day),
            onMenu: () => _openMenu(context, ref, current, isCurrent: true),
          ),
        ),
      for (final plan in plans)
        if (plan.id != current?.id)
          Padding(
            key: ValueKey(plan.id),
            padding: const EdgeInsets.only(bottom: AppTile.gap),
            child: PlanTile(
              plan: plan,
              onTap: () => _openPlan(context, plan),
              onMenu: () => _openMenu(context, ref, plan, isCurrent: false),
            ),
          ),
    ];
  }

  Widget _empty(AppColors c, {required VoidCallback onCreate}) {
    return AppTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WeekStrip(),
          const SizedBox(height: 14),
          Text(
            'Build your training week',
            style: AppTheme.tileText(20, color: c.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Name a plan, then add exercises to each day.',
            style: AppTheme.tileText(14, color: c.textSecondary),
          ),
          const SizedBox(height: 16),
          TileButton(label: 'Create plan', inked: true, onTap: onCreate),
        ],
      ),
    );
  }

  // The current plan's tile before it has anything to show
  Widget _loading() {
    return Semantics(
      label: 'Loading your plans',
      child: const AppTile(
        padding: EdgeInsets.fromLTRB(14, 100, 14, 14),
        child: WeekStrip(),
      ),
    );
  }

  Widget _error(AppColors c, WidgetRef ref) {
    return AppTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Couldn't load your plans",
            style: AppTheme.tileText(20, color: c.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Check your connection, then try again.',
            style: AppTheme.tileText(14, color: c.textSecondary),
          ),
          const SizedBox(height: 16),
          TileButton(
            label: 'Try again',
            inked: true,
            onTap: () => ref.invalidate(plansProvider),
          ),
        ],
      ),
    );
  }
}
