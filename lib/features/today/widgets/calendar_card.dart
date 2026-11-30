import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/segment_digits.dart';

const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

// This week with a pin on the chosen day. The exercise count is a sample
class CalendarCard extends StatefulWidget {
  const CalendarCard({super.key});

  @override
  State<CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<CalendarCard> {
  late DateTime _selected = _today;

  static DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final today = _today;
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final week = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];

    return AppTile(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dayNames(c, week),
          const SizedBox(height: 14),
          _summary(c, isToday: _selected == today),
          const SizedBox(height: 8),
          Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _pin(c),
                  const SizedBox(height: 2),
                  _dates(c, week),
                ],
              ),
              Positioned.fill(child: _dayButtons(week)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayNames(AppColors c, List<DateTime> week) {
    return Container(
      height: 28,
      decoration: ShapeDecoration(color: c.ink, shape: const StadiumBorder()),
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (final day in week)
              Expanded(
                child: Center(
                  child: Text(
                    _days[day.weekday - 1].substring(0, 3),
                    maxLines: 1,
                    style: AppTheme.tileText(12, color: c.onInk),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary(AppColors c, {required bool isToday}) {
    final dayName = _days[_selected.weekday - 1];

    return Row(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: c.ink,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Center(
            child: SegmentDigits(
              '${_selected.day}'.padLeft(2, '0'),
              height: 48,
              color: c.onInk,
              label: '${_selected.day}',
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      _months[_selected.month - 1],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tileText(14, color: c.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dayName,
                    style: AppTheme.tileText(14, color: c.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Shrinks for "Wednesday's workout"
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isToday ? "Today's workout" : "$dayName's workout",
                  style: AppTheme.tileText(
                    25,
                    color: c.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '6 exercises, 18 sets',
                style: AppTheme.tileText(14, color: c.ink),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Slides along to the selected date
  Widget _pin(AppColors c) {
    const size = 20.0;

    return AnimatedAlign(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      alignment: Alignment((_selected.weekday - 4) / 3, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / 7,
        child: Center(
          heightFactor: 1,
          // A Material icon until the svg is added
          child: SvgPicture.asset(
            'assets/icons/home_pin.svg',
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(c.ink, BlendMode.srcIn),
            excludeFromSemantics: true,
            placeholderBuilder: (_) => const SizedBox.square(dimension: size),
            errorBuilder: (_, _, _) =>
                Icon(Icons.location_on_rounded, size: size, color: c.ink),
          ),
        ),
      ),
    );
  }

  Widget _dates(AppColors c, List<DateTime> week) {
    return Container(
      height: 32,
      decoration: ShapeDecoration(color: c.ink, shape: const StadiumBorder()),
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (final day in week)
              Expanded(
                child: Center(
                  child: Text(
                    '${day.day}'.padLeft(2, '0'),
                    maxLines: 1,
                    style: AppTheme.tileText(
                      15,
                      color: c.onInk,
                      weight: day == _selected
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Covers the pin row too, so the slim bar stays easy to tap
  Widget _dayButtons(List<DateTime> week) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in week)
          Expanded(
            child: Semantics(
              button: true,
              selected: day == _selected,
              label: '${_days[day.weekday - 1]} ${day.day}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _selected = day),
              ),
            ),
          ),
      ],
    );
  }
}
