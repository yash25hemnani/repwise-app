import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/utils/workout_format.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/day_pin.dart';
import 'package:repwise/features/plans/models/plan_day_model.dart';
import 'package:repwise/features/plans/models/plan_model.dart';
import 'package:repwise/features/plans/widgets/week_strip.dart';

// A week strip to choose a day from, with a notch under the chosen one
class WeekPicker extends StatelessWidget {
  const WeekPicker({
    super.key,
    required this.plan,
    required this.selected,
    required this.onSelect,
    this.pinToday = false,
  });

  // Every day is a rest day without a plan
  final PlanModel? plan;
  final PlanWeekday selected;
  final ValueChanged<PlanWeekday> onSelect;
  final bool pinToday;

  static const _height = 44.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Stack(
      children: [
        ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pinToday) ...[
                DayColumn(
                  day: PlanWeekday.fromDate(DateTime.now()),
                  child: DayPin(color: c.ink),
                ),
                const SizedBox(height: 2),
              ],
              AppTile(
                padding: EdgeInsets.zero,
                radius: _height / 2,
                child: WeekStrip(
                  plan: plan,
                  selected: selected,
                  height: _height,
                  fontSize: 14,
                  track: AppColors.transparent,
                ),
              ),
              const SizedBox(height: 7),
              DayColumn(
                day: selected,
                child: CustomPaint(
                  size: const Size(16, 9),
                  painter: _NotchPainter(c.ink),
                ),
              ),
            ],
          ),
        ),
        Positioned.fill(child: _dayButtons()),
      ],
    );
  }

  // Covers the pin and the notch too, so the days are easy to tap
  Widget _dayButtons() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in PlanWeekday.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: d == selected,
              label: '${d.label}, ${_contents(d)}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(d),
              ),
            ),
          ),
      ],
    );
  }

  String _contents(PlanWeekday d) {
    final day = plan?.day(d) ?? PlanDayModel.rest;
    return day.isRest ? 'rest day' : countLabel(day.setCount, 'set');
  }
}

// A triangle pointing up, with its corners softened
class _NotchPainter extends CustomPainter {
  const _NotchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 1)
      ..lineTo(size.width - 1, size.height - 1)
      ..lineTo(1, size.height - 1)
      ..close();

    canvas
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_NotchPainter old) => old.color != color;
}
