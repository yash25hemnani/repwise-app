import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/arc_menu.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/exercises/screens/exercise_picker_screen.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_exercise_model.dart';
import 'package:repwise/features/plans/models/plan_model.dart';
import 'package:repwise/features/plans/providers/plan_provider.dart';
import 'package:repwise/features/plans/services/plan_actions_service.dart';
import 'package:repwise/features/plans/sheets/copy_day_sheet.dart';
import 'package:repwise/features/plans/sheets/day_actions_sheet.dart';
import 'package:repwise/features/plans/sheets/exercise_sets_sheet.dart';
import 'package:repwise/features/plans/sheets/plan_actions_sheet.dart';
import 'package:repwise/features/plans/sheets/plan_name_sheet.dart';
import 'package:repwise/features/plans/widgets/plan_day_tile.dart';
import 'package:repwise/features/plans/widgets/plan_menu_button.dart';
import 'package:repwise/features/plans/widgets/plans_menu.dart';
import 'package:repwise/features/plans/widgets/week_picker.dart';

// One plan's week, a day at a time
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, required this.planId, required this.initialDay});

  final String planId;
  final PlanWeekday initialDay;

  static Future<void> open(
    BuildContext context,
    String planId,
    PlanWeekday day,
  ) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlanScreen(planId: planId, initialDay: day),
      ),
    );
  }

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  // Slower drags aren't swipes
  static const _swipeSpeed = 300.0;

  final _scroll = ScrollController();

  late PlanWeekday _weekday = widget.initialDay;

  // The last one loaded, shown while the page closes after a delete
  PlanModel? _plan;
  bool _closing = false;

  // A new order, shown until the plan it was made on updates
  ({PlanModel plan, PlanWeekday weekday, PlanDayModel day})? _reordered;

  PlanDayModel _day(PlanModel plan) {
    final moved = _reordered;
    return moved != null &&
            identical(moved.plan, plan) &&
            moved.weekday == _weekday
        ? moved.day
        : plan.day(_weekday);
  }

  void _select(PlanWeekday weekday) {
    if (weekday == _weekday) return;
    setState(() => _weekday = weekday);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _swipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed.abs() < _swipeSpeed) return;

    final index = _weekday.index + (speed < 0 ? 1 : -1);
    if (index < 0 || index >= PlanWeekday.values.length) return;
    _select(PlanWeekday.values[index]);
  }

  // Undo puts the day back as it was
  void _saveDay(
    PlanModel plan,
    PlanWeekday weekday,
    PlanDayModel day, {
    String? done,
    PlanDayModel? before,
  }) {
    final repo = ref.read(planRepositoryProvider);
    PlanActionsService.write(
      context,
      ref,
      (uid) => repo.updateDay(uid, plan.id, weekday, day),
      done: done,
      undo: before == null
          ? null
          : (uid) => repo.updateDay(uid, plan.id, weekday, before),
    );
  }

  void _reorder(PlanModel plan, List<PlanExerciseModel> exercises) {
    final day = _day(plan).copyWith(exercises: exercises);
    setState(() => _reordered = (plan: plan, weekday: _weekday, day: day));
    _saveDay(plan, _weekday, day);
  }

  Future<void> _openPlanMenu(PlanModel plan, {required bool isCurrent}) async {
    final action = await PlanActionsSheet.show(
      context,
      plan: plan,
      isCurrent: isCurrent,
    );
    if (action == null || !mounted) return;

    await PlanActionsService.run(
      context,
      ref,
      plan,
      action,
      onDeleted: () {
        _closing = true;
        Navigator.pop(context);
      },
    );
  }

  Future<void> _openDayMenu(PlanModel plan) async {
    final weekday = _weekday;
    final day = _day(plan);

    final action = await DayActionsSheet.show(context, weekday: weekday);
    if (action == null || !mounted) return;

    switch (action) {
      case DayAction.rename:
        final title = await PlanNameSheet.show(
          context,
          title: 'Rename ${weekday.label}',
          action: 'Save',
          initial: day.title,
          hint: 'Push',
          emptyError: null,
        );
        if (title == null || title == day.title || !mounted) return;
        _saveDay(plan, weekday, day.copyWith(title: title));

      case DayAction.copy:
        final to = await CopyDaySheet.show(context, plan: plan, from: weekday);
        if (to == null || !mounted) return;
        _saveDay(
          plan,
          to,
          day,
          done: 'Copied to ${to.label}',
          before: plan.day(to),
        );

      case DayAction.clear:
        _saveDay(
          plan,
          weekday,
          PlanDayModel.rest,
          done: '${weekday.label} cleared',
          before: day,
        );
    }
  }

  // Saves once the sheet closes, against the day as it is by then
  Future<void> _openExercise(PlanModel plan, PlanExerciseModel exercise) async {
    final weekday = _weekday;

    final edit = await ExerciseSetsSheet.show(
      context,
      exercise: exercise,
      weekday: weekday,
    );
    if (edit == null || !mounted) return;

    final latest = ref.read(planProvider(plan.id)) ?? plan;
    final day = weekday == _weekday ? _day(latest) : latest.day(weekday);
    if (!day.exercises.any((e) => e.id == exercise.id)) return;

    if (edit.removed) {
      _saveDay(
        latest,
        weekday,
        day.copyWith(
          exercises: [
            for (final e in day.exercises)
              if (e.id != exercise.id) e,
          ],
        ),
        done: 'Removed ${exercise.name}',
        before: day,
      );
      return;
    }

    _saveDay(
      latest,
      weekday,
      day.copyWith(
        exercises: [
          for (final e in day.exercises)
            e.id == exercise.id ? e.copyWith(sets: edit.sets) : e,
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final live = ref.watch(planProvider(widget.planId));
    final isCurrent = ref.watch(activePlanIdProvider) == widget.planId;

    final gone = live == null && _plan != null && !_closing;
    final plan = _plan = live ?? _plan;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(c, gone ? null : plan, isCurrent: isCurrent),
                if (gone)
                  _gone(c)
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: WeekPicker(
                      plan: plan,
                      selected: _weekday,
                      onSelect: _select,
                      pinToday: isCurrent,
                    ),
                  ),
                  if (plan != null) Expanded(child: _body(plan)),
                ],
              ],
            ),
          ),
          const Positioned.fill(child: PlansMenu()),
        ],
      ),
    );
  }

  Widget _header(AppColors c, PlanModel? plan, {required bool isCurrent}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
              iconSize: 24,
              color: c.ink,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  plan?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tileText(
                    22,
                    color: c.ink,
                    weight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
              ),
            ),
            if (plan != null)
              PlanMenuButton(
                name: plan.name,
                color: c.ink,
                onTap: () => _openPlanMenu(plan, isCurrent: isCurrent),
              ),
          ],
        ),
      ),
    );
  }

  // Swiping sideways moves a day along
  Widget _body(PlanModel plan) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onHorizontalDragEnd: _swipe,
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              5,
              16,
              ArcMenu.clearance + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: PlanDayTile(
              weekday: _weekday,
              day: _day(plan),
              onMenu: () => _openDayMenu(plan),
              onExerciseTap: (exercise) => _openExercise(plan, exercise),
              onReorder: (exercises) => _reorder(plan, exercises),
              onAdd: () =>
                  ExercisePickerScreen.open(context, plan.id, _weekday),
            ),
          ),
        ],
      ),
    );
  }

  // Deleted on another device
  Widget _gone(AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: AppTile(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'This plan was deleted',
              style: AppTheme.tileText(
                20,
                color: c.ink,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            TileButton(
              label: 'Back to plans',
              inked: true,
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
