import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/segment_digits.dart';
import 'package:repwise/core/widgets/sheet_row.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/exercises/widgets/exercise_thumb.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_exercise_model.dart';
import 'package:repwise/features/plans/models/plan_set_model.dart';
import 'package:repwise/features/plans/widgets/set_value_field.dart';

// The sets as they were when the sheet closed, or the exercise removed
typedef ExerciseSetsEdit = ({bool removed, List<PlanSetModel> sets});

// Edits one exercise's target sets. Changes are kept however the sheet
// closes, so a swipe down doesn't lose them
class ExerciseSetsSheet extends StatefulWidget {
  const ExerciseSetsSheet({
    super.key,
    required this.exercise,
    required this.weekday,
    required this.onChanged,
  });

  final PlanExerciseModel exercise;
  final PlanWeekday weekday;
  final ValueChanged<List<PlanSetModel>> onChanged;

  // Null when nothing changed
  static Future<ExerciseSetsEdit?> show(
    BuildContext context, {
    required PlanExerciseModel exercise,
    required PlanWeekday weekday,
  }) async {
    var sets = exercise.sets;

    final removed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ExerciseSetsSheet(
        exercise: exercise,
        weekday: weekday,
        onChanged: (changed) => sets = changed,
      ),
    );

    if (removed == true) return (removed: true, sets: const <PlanSetModel>[]);
    if (_same(sets, exercise.sets)) return null;
    return (removed: false, sets: sets);
  }

  static bool _same(List<PlanSetModel> a, List<PlanSetModel> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].reps != b[i].reps ||
          a[i].weightKg != b[i].weightKg ||
          a[i].durationSec != b[i].durationSec) {
        return false;
      }
    }
    return true;
  }

  @override
  State<ExerciseSetsSheet> createState() => _ExerciseSetsSheetState();
}

// One set's two boxes: reps and kg, or minutes and seconds when timed
class _SetFields {
  _SetFields(this.key, String first, String second)
    : first = TextEditingController(text: first),
      second = TextEditingController(text: second);

  final int key;
  final TextEditingController first;
  final TextEditingController second;

  void dispose() {
    first.dispose();
    second.dispose();
  }
}

class _ExerciseSetsSheetState extends State<ExerciseSetsSheet> {
  static const _maxSets = 20;

  static final _reps = RegExp(r'^\d{0,3}$');
  static final _kg = RegExp(r'^\d{0,4}([.,]\d{0,2})?$');
  static final _minutes = RegExp(r'^\d{0,3}$');
  static final _seconds = RegExp(r'^\d{0,2}$');

  late final bool _timed = widget.exercise.logType == ExerciseLogType.timed;

  // Keys keep each row's boxes in place when one above is removed
  int _nextKey = 0;
  late final List<_SetFields> _fields = [
    for (final s in widget.exercise.sets) _fieldsFor(s),
  ];

  _SetFields _fieldsFor(PlanSetModel s) {
    final key = _nextKey++;
    if (_timed) {
      final d = s.durationSec;
      return _SetFields(
        key,
        d == null ? '' : '${d ~/ 60}',
        d == null ? '' : (d % 60).toString().padLeft(2, '0'),
      );
    }
    return _SetFields(
      key,
      s.reps == null ? '' : '${s.reps}',
      s.weightKg == null ? '' : formatKg(s.weightKg!),
    );
  }

  PlanSetModel _setFrom(_SetFields f) {
    if (_timed) {
      final m = int.tryParse(f.first.text);
      final s = int.tryParse(f.second.text);
      if (m == null && s == null) return const PlanSetModel();

      final seconds = (m ?? 0) * 60 + (s ?? 0).clamp(0, 59);
      return PlanSetModel(durationSec: seconds);
    }
    return PlanSetModel(
      reps: int.tryParse(f.first.text),
      weightKg: double.tryParse(f.second.text.replaceAll(',', '.')),
    );
  }

  void _changed() => widget.onChanged([for (final f in _fields) _setFrom(f)]);

  // A new set starts as a copy of the last one
  void _addSet() {
    final last = _fields.lastOrNull;
    setState(() {
      _fields.add(
        _SetFields(_nextKey++, last?.first.text ?? '', last?.second.text ?? ''),
      );
    });
    _changed();
  }

  void _removeSet(int i) {
    final gone = _fields[i];
    setState(() => _fields.removeAt(i));
    _changed();

    // Its boxes are still on screen until the next frame
    WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
  }

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(c),
                    const SizedBox(height: 14),
                    _setsTile(c),
                    const SizedBox(height: AppTile.gap),
                    TileButton(
                      label: 'Done',
                      inked: true,
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              SheetRow(
                icon: Icons.delete_outline_rounded,
                label: 'Remove from ${widget.weekday.label}',
                color: c.redText,
                onTap: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AppColors c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          ExerciseThumb(url: widget.exercise.thumbUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.exercise.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.tileText(
                    20,
                    color: c.ink,
                    weight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                Text(
                  widget.weekday.label,
                  style: AppTheme.tileText(14, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Column names, a row per set, and Add set at the bottom
  Widget _setsTile(AppColors c) {
    final small = AppTheme.tileText(14, color: c.textSecondary);
    final (firstName, secondName) = _timed ? ('Min', 'Sec') : ('Reps', 'Kg');

    return AppTile(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: _line(
              const EdgeInsets.fromLTRB(14, 12, 4, 2),
              Text('Set', style: small),
              Text(firstName, textAlign: TextAlign.center, style: small),
              Text(secondName, textAlign: TextAlign.center, style: small),
              const SizedBox.shrink(),
            ),
          ),
          for (var i = 0; i < _fields.length; i++)
            KeyedSubtree(
              key: ValueKey(_fields[i].key),
              child: _setRow(c, i, firstName, secondName),
            ),
          if (_fields.length < _maxSets) ...[
            const SizedBox(height: 6),
            Divider(height: 1, thickness: 1, color: c.tileFill),
            _addRow(c),
          ] else
            const SizedBox(height: 10),
        ],
      ),
    );
  }

  // The set number, two boxes and a remove button, lined up with the names
  Widget _line(
    EdgeInsets padding,
    Widget number,
    Widget first,
    Widget second,
    Widget end,
  ) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          SizedBox(width: 36, child: number),
          const SizedBox(width: 10),
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
          const SizedBox(width: 4),
          SizedBox(width: 48, child: end),
        ],
      ),
    );
  }

  Widget _setRow(AppColors c, int i, String firstName, String secondName) {
    final f = _fields[i];
    final n = i + 1;

    return _line(
      const EdgeInsets.fromLTRB(14, 4, 4, 4),
      Align(
        alignment: Alignment.centerLeft,
        child: SegmentDigits('$n', height: 18, color: c.ink, label: 'Set $n'),
      ),
      SetValueField(
        controller: f.first,
        label: 'Set $n, ${firstName.toLowerCase()}',
        pattern: _timed ? _minutes : _reps,
        onChanged: (_) => _changed(),
      ),
      SetValueField(
        controller: f.second,
        label: 'Set $n, ${secondName.toLowerCase()}',
        pattern: _timed ? _seconds : _kg,
        decimal: !_timed,
        onChanged: (_) => _changed(),
      ),
      // An exercise keeps at least one set; removing it is below the tile
      IconButton(
        onPressed: _fields.length > 1 ? () => _removeSet(i) : null,
        tooltip: 'Remove set $n',
        iconSize: 22,
        color: c.ink,
        disabledColor: c.tileFill,
        icon: const Icon(Icons.close_rounded),
      ),
    );
  }

  Widget _addRow(AppColors c) {
    return Semantics(
      button: true,
      label: 'Add set',
      onTap: _addSet,
      excludeSemantics: true,
      child: InkWell(
        onTap: _addSet,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: ShapeDecoration(
                  shape: CircleBorder(
                    side: BorderSide(color: c.ink, width: AppTile.line),
                  ),
                ),
                child: Icon(Icons.add_rounded, size: 22, color: c.ink),
              ),
              const SizedBox(width: 12),
              Text(
                'Add set',
                style: AppTheme.tileText(
                  16,
                  color: c.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
