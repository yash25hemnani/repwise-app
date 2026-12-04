import 'package:repwise/features/plans/models/plan_exercise_model.dart';

// Weight without trailing zeros, e.g. 60.0 → "60", 62.5 → "62.5"
String formatKg(double kg) =>
    kg.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

// Minutes and seconds, e.g. 1200 → "20:00", 45 → "0:45"
String formatDuration(int seconds) {
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

// Whole kilos with thousands commas, e.g. 4320.5 → "4,321"
String formatThousands(double kg) => kg
    .round()
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

// Workout length, e.g. "48 min" or "1 h 12 min"
String formatElapsed(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  return h == 0 ? '$m min' : '$h h $m min';
}

// A running clock, e.g. "00:45", "12:05" or "1:02:05"
String formatClock(Duration d) {
  final h = d.inHours;
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return h == 0 ? '$m:$s' : '$h:$m:$s';
}

String countLabel(int n, String one, [String? many]) =>
    '$n ${n == 1 ? one : many ?? '${one}s'}';

// One set's values, e.g. "10 reps, 60 kg", "10 reps" or "5:00". Empty when
// nothing is filled in
String formatSet({int? reps, double? weightKg, int? durationSec}) {
  if (durationSec != null) return formatDuration(durationSec);
  return [
    if (reps != null) countLabel(reps, 'rep'),
    if (weightKg != null) '${formatKg(weightKg)} kg',
  ].join(', ');
}

// An exercise's targets without the set count, e.g. "10 reps, 60 kg",
// "12, 10, 8 reps, 60 to 70 kg" or "5:00"
String setsTargets(PlanExerciseModel exercise) {
  final sets = exercise.sets;
  if (sets.isEmpty) return 'No sets yet';

  // One value when every set has the same, otherwise each in order
  String each<T>(Iterable<T?> values, String Function(T) format) {
    final list = [for (final v in values) v == null ? '-' : format(v)];
    return list.toSet().length == 1 ? list.first : list.join(', ');
  }

  if (exercise.logType == ExerciseLogType.timed) {
    final times = sets.map((s) => s.durationSec);
    if (times.every((t) => t == null)) return 'No target yet';
    return each(times, formatDuration);
  }

  final reps = sets.map((s) => s.reps);
  final kgs = [
    for (final s in sets)
      if (s.weightKg != null) s.weightKg!,
  ]..sort();

  final parts = [
    if (reps.any((r) => r != null))
      '${each(reps, (r) => '$r')} ${reps.every((r) => r == 1) ? 'rep' : 'reps'}',
    if (kgs.isNotEmpty)
      kgs.first == kgs.last
          ? '${formatKg(kgs.first)} kg'
          : '${formatKg(kgs.first)} to ${formatKg(kgs.last)} kg',
  ];
  return parts.isEmpty ? 'No target yet' : parts.join(', ');
}
