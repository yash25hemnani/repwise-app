import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';

// Plain bell beside the greeting
class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'Notifications',
      iconSize: 24,
      color: context.colors.ink,
      icon: const Icon(Icons.notifications_none_rounded),
    );
  }
}
