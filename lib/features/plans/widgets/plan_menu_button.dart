import 'package:flutter/material.dart';

// Three dots for a plan or one of its days
class PlanMenuButton extends StatelessWidget {
  const PlanMenuButton({
    super.key,
    required this.name,
    required this.color,
    required this.onTap,
  });

  final String name;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'Options for $name',
      iconSize: 24,
      color: color,
      icon: const Icon(Icons.more_vert_rounded),
    );
  }
}
