import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/day_pin.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_model.dart';

// A plan's week as one bar, Monday first. Training days are inked, and
// neighbouring ones join into one pill
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    this.plan,
    this.pinToday = false,
    this.selected,
    this.height = 28,
    this.fontSize = 12,
    this.track,
  });

  // Every day is a rest day without a plan
  final PlanModel? plan;

  // Puts the pin above today
  final bool pinToday;

  // Set in bold, in place of today
  final PlanWeekday? selected;

  final double height;
  final double fontSize;

  // Behind the rest days
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final plan = this.plan;
    final today = pinToday ? PlanWeekday.fromDate(DateTime.now()) : null;
    final training = [
      for (final d in PlanWeekday.values) plan != null && !plan.day(d).isRest,
    ];
    final names = [
      for (final d in PlanWeekday.values)
        if (training[d.index]) d.label,
    ];

    return Semantics(
      label: names.isEmpty ? null : 'Training days: ${names.join(', ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (today != null) ...[
            DayColumn(day: today, child: DayPin(color: c.ink)),
            const SizedBox(height: 2),
          ],
          SizedBox(
            height: height,
            child: CustomPaint(
              painter: _StripPainter(
                training: training,
                track: track ?? c.track,
                ink: c.ink,
              ),
              child: Row(
                children: [
                  for (final d in PlanWeekday.values)
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            d.short,
                            maxLines: 1,
                            style: AppTheme.tileText(
                              fontSize,
                              color: training[d.index]
                                  ? c.onInk
                                  : c.textSecondary,
                              weight: d == (selected ?? today)
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Centres its child on one day of a week bar, and slides when the day changes
class DayColumn extends StatelessWidget {
  const DayColumn({super.key, required this.day, required this.child});

  final PlanWeekday day;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedAlign(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      alignment: Alignment((day.index - 3) / 3, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / 7,
        child: Center(heightFactor: 1, child: child),
      ),
    );
  }
}

// The track and a pill over each run of training days
class _StripPainter extends CustomPainter {
  const _StripPainter({
    required this.training,
    required this.track,
    required this.ink,
  });

  final List<bool> training;
  final Color track;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final column = size.width / training.length;
    final radius = Radius.circular(size.height / 2);

    void pill(double left, double right, Color color) => canvas.drawRRect(
      RRect.fromLTRBR(left, 0, right, size.height, radius),
      Paint()..color = color,
    );

    pill(0, size.width, track);

    var day = 0;
    while (day < training.length) {
      if (!training[day]) {
        day++;
        continue;
      }
      final first = day;
      while (day < training.length && training[day]) {
        day++;
      }
      pill(first * column, day * column, ink);
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      !listEquals(old.training, training) ||
      old.track != track ||
      old.ink != ink;
}
