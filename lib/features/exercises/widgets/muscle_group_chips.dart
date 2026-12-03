import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/features/exercises/models/muscle_group_model.dart';

// A sideways row of muscle group filters. Null is All
class MuscleGroupChips extends StatelessWidget {
  const MuscleGroupChips({
    super.key,
    required this.groups,
    required this.selected,
    required this.onSelect,
  });

  final List<MuscleGroupModel> groups;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final options = <(String?, String)>[
      (null, 'All'),
      for (final g in groups) (g.id, g.name),
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (id, name) = options[i];
          return _Chip(
            label: name,
            selected: id == selected,
            onTap: () => onSelect(id),
          );
        },
      ),
    );
  }
}

// Ink when selected, otherwise outlined on the tile colour
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = StadiumBorder(
      side: BorderSide(color: c.ink, width: AppTile.line),
    );

    // The pill is shorter than its 48 tall touch area
    return Center(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? c.ink : c.card,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                label,
                style: AppTheme.tileText(
                  14,
                  color: selected ? c.onInk : c.ink,
                  weight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
