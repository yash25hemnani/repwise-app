// The heaviest set ticked this week
class HeaviestSet {
  final String exerciseName;
  final double weightKg;

  const HeaviestSet({required this.exerciseName, required this.weightKg});
}

// This week's progress through the active plan, from finished workouts only
class WeekTotalsModel {
  final int doneDays;
  final int plannedDays;
  // Null until a weighted set is logged this week
  final HeaviestSet? heaviest;

  const WeekTotalsModel({
    required this.doneDays,
    required this.plannedDays,
    this.heaviest,
  });
}
