import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/widgets/app_tile.dart';

class ArcMenuItem {
  const ArcMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

// Round menu button at the bottom right. Opens its items in an arc, the first
// straight up and the last straight left. Needs the whole screen to draw on,
// so stack it over the page, outside any SafeArea
class ArcMenu extends StatefulWidget {
  const ArcMenu({super.key, required this.items});

  // Two or more
  final List<ArcMenuItem> items;

  // Keeps the end of a page and snackbars clear of the button
  static const clearance = _margin + _buttonSize + _margin;

  static const _margin = 16.0;
  static const _buttonSize = 60.0;
  static const _itemSize = 54.0;

  // From the button's centre to each item's centre
  static const _radius = 108.0;

  @override
  State<ArcMenu> createState() => _ArcMenuState();
}

class _ArcMenuState extends State<ArcMenu>
    with SingleTickerProviderStateMixin {
  static const _itemMs = 260;
  static const _staggerMs = 30;

  late final int _totalMs =
      _itemMs + _staggerMs * (widget.items.length - 1);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs),
    reverseDuration: const Duration(milliseconds: 180),
  );

  late final CurvedAnimation _icon = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  late final List<CurvedAnimation> _moves = [
    for (var i = 0; i < widget.items.length; i++) _move(i),
  ];

  bool _open = false;

  CurvedAnimation _move(int i) {
    final start = _staggerMs * i / _totalMs;
    final end = (_staggerMs * i + _itemMs) / _totalMs;

    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: Curves.easeOutBack),
      reverseCurve: Interval(start, end, curve: Curves.easeInCubic),
    );
  }

  void _setOpen(bool open) {
    if (open == _open) return;
    setState(() => _open = open);

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = open ? 1 : 0;
    } else if (open) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _choose(ArcMenuItem item) {
    _setOpen(false);
    item.onTap();
  }

  @override
  void dispose() {
    for (final move in _moves) {
      move.dispose();
    }
    _icon.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inset = MediaQuery.paddingOf(context);
    final right = inset.right + ArcMenu._margin;
    final bottom = inset.bottom + ArcMenu._margin;

    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setOpen(false);
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(
          children: [
            // Nothing is built while closed, so nothing can be tapped or read
            if (_open || !_controller.isDismissed) ...[
              Positioned.fill(child: _backdrop(c)),
              for (var i = 0; i < widget.items.length; i++)
                _item(c, i, right: right, bottom: bottom),
            ],
            // Keyed so it keeps its ripple and focus as items come and go
            Positioned(
              key: const ValueKey('button'),
              right: right,
              bottom: bottom,
              child: _button(c),
            ),
          ],
        ),
      ),
    );
  }

  // Fades the page and closes the menu when tapped
  Widget _backdrop(AppColors c) {
    return BlockSemantics(
      blocking: _open,
      child: IgnorePointer(
        ignoring: !_open,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () => _setOpen(false),
          child: ColoredBox(
            color: c.background.withValues(alpha: 0.7 * _controller.value),
          ),
        ),
      ),
    );
  }

  Widget _item(
    AppColors c,
    int i, {
    required double right,
    required double bottom,
  }) {
    final item = widget.items[i];
    final move = _moves[i].value;
    final angle = math.pi / 2 * i / (widget.items.length - 1);
    final distance = ArcMenu._radius * move;
    const centre = (ArcMenu._buttonSize - ArcMenu._itemSize) / 2;

    return Positioned(
      right: right + centre + distance * math.sin(angle),
      bottom: bottom + centre + distance * math.cos(angle),
      child: Transform.scale(
        scale: 0.4 + 0.6 * move,
        child: IgnorePointer(
          ignoring: !_open,
          child: ExcludeSemantics(
            excluding: !_open,
            child: Tooltip(
              message: item.label,
              excludeFromSemantics: true,
              child: _circle(
                c,
                size: ArcMenu._itemSize,
                fill: c.card,
                label: item.label,
                onTap: () => _choose(item),
                child: Icon(item.icon, size: 24, color: c.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(AppColors c) {
    return _circle(
      c,
      size: ArcMenu._buttonSize,
      fill: c.ink,
      label: _open ? 'Close menu' : 'Open menu',
      onTap: () => _setOpen(!_open),
      child: CustomPaint(
        painter: _MenuIconPainter(progress: _icon.value, color: c.onInk),
      ),
    );
  }

  Widget _circle(
    AppColors c, {
    required double size,
    required Color fill,
    required String label,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              offset: const Offset(0, 3),
              blurRadius: 2,
            ),
          ],
        ),
        child: Material(
          color: fill,
          shape: CircleBorder(
            side: BorderSide(color: c.ink, width: AppTile.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: size,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

// Three lines at 0, an X at 1
class _MenuIconPainter extends CustomPainter {
  const _MenuIconPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  static const _width = 22.0;
  static const _thickness = 2.4;
  static const _spacing = 6.5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _thickness
      ..strokeCap = StrokeCap.round;

    // Round ends add half the thickness each side
    const half = (_width - _thickness) / 2;

    void line(double y, double turn, double length) {
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2 + y)
        ..rotate(turn)
        ..drawLine(Offset(-length, 0), Offset(length, 0), paint)
        ..restore();
    }

    final y = _spacing * (1 - progress);
    final turn = math.pi / 4 * progress;

    line(-y, turn, half);
    line(y, -turn, half);
    if (progress < 1) line(0, 0, half * (1 - progress));
  }

  @override
  bool shouldRepaint(_MenuIconPainter old) =>
      old.progress != progress || old.color != color;
}
