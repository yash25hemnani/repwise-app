import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Pin that marks a day above a week bar
class DayPin extends StatelessWidget {
  const DayPin({super.key, required this.color});

  static const size = 20.0;

  final Color color;

  @override
  Widget build(BuildContext context) {
    // A Material icon until the svg is added
    return SvgPicture.asset(
      'assets/icons/home_pin.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
      placeholderBuilder: (_) => const SizedBox.square(dimension: size),
      errorBuilder: (_, _, _) =>
          Icon(Icons.location_on_rounded, size: size, color: color),
    );
  }
}
