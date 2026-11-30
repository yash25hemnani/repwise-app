import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/providers/plan_provider.dart';
import 'package:repwise/features/sessions/models/session_set_model.dart';
import 'package:repwise/features/sessions/models/week_totals_model.dart';
import 'package:repwise/features/sessions/providers/session_provider.dart';

// Null until the sessions land
final weekTotalsProvider = Provider<WeekTotalsModel?>((ref) {
  if (!ref.watch(recentSessionsProvider).hasValue) return null;

  final plan = ref.watch(activePlanProvider);
  // Plan days trained, so repeating a day can't make it "5 of 4"
  final done = <PlanWeekday>{};
  HeaviestSet? heaviest;

  for (final s in ref.watch(weekSessionsProvider)) {
    if (s.isActive || s.doneSetCount == 0) continue;

    if (plan != null && s.planId == plan.id && !plan.day(s.weekday).isRest) {
      done.add(s.weekday);
    }

    for (final e in s.exercises) {
      final kg = e.bestSet?.weightKg ?? 0;
      if (kg > (heaviest?.weightKg ?? 0)) {
        heaviest = HeaviestSet(exerciseName: e.name, weightKg: kg);
      }
    }
  }

  return WeekTotalsModel(
    doneDays: done.length,
    plannedDays: plan?.trainingDayCount ?? 0,
    heaviest: heaviest,
  );
});

// Each exercise's best set from the last workout it was in before the given
// day, by library exercise id. Empty for lifts older than the recent sessions
final lastSetsProvider =
    Provider.family<Map<String, SessionSetModel>, DateTime>((ref, day) {
      final sessions = ref.watch(recentSessionsProvider).value ?? const [];
      final last = <String, SessionSetModel>{};

      // Oldest first, so later workouts replace earlier ones
      for (final s in sessions) {
        if (s.isActive || !s.startedAt.isBefore(day)) continue;

        final best = <String, SessionSetModel>{};
        for (final e in s.exercises) {
          final set = e.bestSet;
          if (set == null) continue;

          // An exercise can appear twice in one workout
          final other = best[e.exerciseId];
          if (other == null || set.compareTo(other) > 0) {
            best[e.exerciseId] = set;
          }
        }
        last.addAll(best);
      }
      return last;
    });
