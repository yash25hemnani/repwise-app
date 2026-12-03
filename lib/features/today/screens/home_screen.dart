import 'package:flutter/material.dart';
import 'package:repwise/core/widgets/arc_menu.dart';
import 'package:repwise/core/widgets/page_snack_bar.dart';
import 'package:repwise/features/plans/screens/plans_screen.dart';
import 'package:repwise/features/today/widgets/calendar_card.dart';
import 'package:repwise/features/today/widgets/greeting_header.dart';

// The signed-in page: the greeting, then this week's card, with the menu on top
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, ArcMenu.clearance),
              children: [
                GreetingHeader(
                  onNotifications: () => showPageSnackBar(
                    context,
                    "Notifications aren't ready yet.",
                  ),
                ),
                const SizedBox(height: 8),
                const CalendarCard(),
              ],
            ),
          ),
          Positioned.fill(
            child: ArcMenu(
              items: [
                ArcMenuItem(
                  icon: Icons.calendar_month_outlined,
                  label: 'Plans',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PlansScreen()),
                  ),
                ),
                ArcMenuItem(
                  icon: Icons.insights_rounded,
                  label: 'Progress',
                  onTap: () =>
                      showPageSnackBar(context, "Progress isn't ready yet."),
                ),
                ArcMenuItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () =>
                      showPageSnackBar(context, "Settings isn't ready yet."),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
