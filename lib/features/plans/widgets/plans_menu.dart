import 'package:flutter/material.dart';
import 'package:repwise/core/widgets/arc_menu.dart';
import 'package:repwise/core/widgets/page_snack_bar.dart';

// The floating menu on the plan pages
class PlansMenu extends StatelessWidget {
  const PlansMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return ArcMenu(
      items: [
        ArcMenuItem(
          icon: Icons.home_outlined,
          label: 'Home',
          onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
        ),
        ArcMenuItem(
          icon: Icons.insights_rounded,
          label: 'Progress',
          onTap: () => showPageSnackBar(context, "Progress isn't ready yet."),
        ),
        ArcMenuItem(
          icon: Icons.settings_outlined,
          label: 'Settings',
          onTap: () => showPageSnackBar(context, "Settings isn't ready yet."),
        ),
      ],
    );
  }
}
