import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/exercises/models/exercise_model.dart';
import 'package:repwise/features/exercises/providers/exercise_provider.dart';
import 'package:repwise/features/exercises/widgets/exercise_pick_row.dart';
import 'package:repwise/features/exercises/widgets/exercise_search_field.dart';
import 'package:repwise/features/exercises/widgets/muscle_group_chips.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_exercise_model.dart';
import 'package:repwise/features/plans/providers/plan_provider.dart';
import 'package:repwise/features/plans/services/plan_actions_service.dart';

// Adds library exercises to one day of a plan. Each tap adds one straight away
class ExercisePickerScreen extends ConsumerStatefulWidget {
  const ExercisePickerScreen({
    super.key,
    required this.planId,
    required this.weekday,
  });

  final String planId;
  final PlanWeekday weekday;

  static Future<void> open(
    BuildContext context,
    String planId,
    PlanWeekday weekday,
  ) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExercisePickerScreen(planId: planId, weekday: weekday),
      ),
    );
  }

  @override
  ConsumerState<ExercisePickerScreen> createState() =>
      _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends ConsumerState<ExercisePickerScreen> {
  static const _pageSize = 30;
  static const _debounce = Duration(milliseconds: 250);

  // How close to the end, in pixels, before the next page loads
  static const _loadAhead = 600.0;

  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;

  String _query = '';
  String? _group;
  int _limit = _pageSize;

  // The last results, kept on screen while the next ones load
  ExercisePage? _shown;
  (String, String?)? _shownFor;

  ExerciseQuery get _key =>
      (search: _query, muscleGroupId: _group, limit: _limit);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMore);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearch(String text) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => _setQuery(text.trim()));
  }

  void _setQuery(String text) {
    if (text == _query) return;
    setState(() {
      _query = text;
      _limit = _pageSize;
    });
    _toTop();
  }

  void _clear() {
    _timer?.cancel();
    _search.clear();
    _setQuery('');
  }

  void _selectGroup(String? id) {
    if (id == _group) return;
    setState(() {
      _group = id;
      _limit = _pageSize;
    });
    _toTop();
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  // Only once the current page is in, so it asks for one page at a time
  void _loadMore() {
    final page = ref.read(exerciseSearchProvider(_key)).value;
    if (page == null || !page.hasMore || !_scroll.hasClients) return;
    if (_scroll.position.extentAfter > _loadAhead) return;
    setState(() => _limit += _pageSize);
  }

  void _add(ExerciseModel exercise) {
    HapticFeedback.lightImpact();

    final repo = ref.read(planRepositoryProvider);
    final planId = widget.planId;
    final weekday = widget.weekday;
    late PlanExerciseModel added;

    PlanActionsService.write(
      context,
      ref,
      (uid) {
        added = PlanExerciseModel.fromExercise(
          exercise,
          id: repo.newExerciseId(uid),
        );
        return repo.addExercise(uid, planId, weekday, added);
      },
      done: 'Added ${exercise.name}',
      undo: (uid) => repo.removeExercise(uid, planId, weekday, added),
    );
  }

  // "Barbell, chest" from the equipment and target muscle names
  String _detail(
    ExerciseModel e,
    Map<String, String> equipment,
    Map<String, String> targets,
  ) {
    final parts = [
      for (final name in [equipment[e.equipmentId], targets[e.targetMuscleId]])
        if (name != null && name.trim().isNotEmpty) name.trim(),
    ];
    if (parts.isEmpty) return '';

    // Leaves names like "EZ bar" as they are
    String lower(String s) => s.length > 1 && s[1] == s[1].toUpperCase()
        ? s
        : s[0].toLowerCase() + s.substring(1);

    return [
      parts.first[0].toUpperCase() + parts.first.substring(1),
      for (final p in parts.skip(1)) lower(p),
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final results = ref.watch(exerciseSearchProvider(_key));
    final groups = ref.watch(muscleGroupsProvider).value ?? const [];

    final page = results.value;
    if (page != null) {
      _shown = page;
      _shownFor = (_query, _group);

      // A short page, after filtering, may not fill the screen to scroll
      if (page.hasMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadMore();
        });
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(c),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: ExerciseSearchField(
                controller: _search,
                onChanged: _onSearch,
                onClear: _clear,
              ),
            ),
            MuscleGroupChips(
              groups: groups,
              selected: _group,
              onSelect: _selectGroup,
            ),
            Expanded(child: _results(c, results)),
          ],
        ),
      ),
    );
  }

  Widget _header(AppColors c) {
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
                  'Add to ${widget.weekday.label}',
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
          ],
        ),
      ),
    );
  }

  Widget _results(AppColors c, AsyncValue<ExercisePage> results) {
    final shown = _shown;
    final loading = results.value == null && !results.hasError;

    final Widget content;
    if (shown == null) {
      content = results.hasError
          ? _message(c, "Couldn't load exercises. Check your connection.")
          : _spinner(c);
    } else if (shown.items.isEmpty) {
      // Filtering can empty a page while more are still to come
      content = loading || shown.hasMore
          ? _spinner(c)
          : _query.isEmpty
          ? _message(c, 'No exercises here yet.')
          : _message(
              c,
              'No exercises match "$_query".',
              action: TileButton(label: 'Clear search', onTap: _clear),
            );
    } else {
      // Older results stay dimmed until the new search comes in
      final stale = loading && _shownFor != (_query, _group);
      content = SliverOpacity(
        opacity: stale ? 0.45 : 1,
        sliver: SliverMainAxisGroup(
          slivers: [
            _list(c, shown),
            SliverToBoxAdapter(child: _footer(c, results, shown)),
          ],
        ),
      );
    }

    return CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            16,
            6,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: content,
        ),
      ],
    );
  }

  // One tile, a row per exercise
  Widget _list(AppColors c, ExercisePage page) {
    final equipment = ref.watch(equipmentNamesProvider).value ?? const {};
    final targets = ref.watch(targetMuscleNamesProvider).value ?? const {};
    final day = ref.watch(planProvider(widget.planId))?.day(widget.weekday);

    final counts = <String, int>{};
    for (final e in day?.exercises ?? const <PlanExerciseModel>[]) {
      counts[e.exerciseId] = (counts[e.exerciseId] ?? 0) + 1;
    }

    final items = page.items;
    const corner = Radius.circular(AppTile.defaultRadius - AppTile.line);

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
        padding: const EdgeInsets.all(AppTile.line),
        sliver: SliverList.separated(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final e = items[i];
            return ExercisePickRow(
              key: ValueKey(e.id),
              exercise: e,
              detail: _detail(e, equipment, targets),
              count: counts[e.id] ?? 0,
              dayLabel: widget.weekday.label,
              onTap: () => _add(e),
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? corner : Radius.zero,
                bottom: i == items.length - 1 ? corner : Radius.zero,
              ),
            );
          },
          separatorBuilder: (_, _) => Divider(
            height: 1,
            thickness: 1,
            indent: 14,
            endIndent: 14,
            color: c.tileFill,
          ),
        ),
      ),
    );
  }

  Widget? _footerChild(
    AppColors c,
    AsyncValue<ExercisePage> results,
    ExercisePage shown,
  ) {
    final small = AppTheme.tileText(14, color: c.textSecondary);

    if (results.hasError) {
      return Text("Couldn't load more. Check your connection.", style: small);
    }
    if (!shown.hasMore) return null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: c.ink),
        ),
        const SizedBox(width: 10),
        Text('Loading more', style: small),
      ],
    );
  }

  Widget _footer(
    AppColors c,
    AsyncValue<ExercisePage> results,
    ExercisePage shown,
  ) {
    final child = _footerChild(c, results, shown);
    if (child == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(child: child),
    );
  }

  Widget _spinner(AppColors c) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Center(
          child: SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 2.6, color: c.ink),
          ),
        ),
      ),
    );
  }

  Widget _message(AppColors c, String text, {Widget? action}) {
    return SliverToBoxAdapter(
      child: AppTile(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, style: AppTheme.tileText(16, color: c.ink)),
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    );
  }
}
