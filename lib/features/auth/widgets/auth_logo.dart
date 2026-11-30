import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:repwise/core/theme/app_colors.dart';

// Repwise plate that turns while signing in
class AuthLogo extends StatefulWidget {
  const AuthLogo({super.key, required this.size, required this.turning});

  final double size;
  final bool turning;

  @override
  State<AuthLogo> createState() => _AuthLogoState();
}

class _AuthLogoState extends State<AuthLogo>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(AuthLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turning != widget.turning) _update();
  }

  void _update() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = 0;
    } else if (widget.turning) {
      _turn.repeat();
    } else if (_turn.isAnimating) {
      // Rolls on to upright instead of snapping back
      _turn.animateTo(1, curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _turn,
      child: SvgPicture.asset(
        'assets/icons/repwise_logo.svg',
        width: widget.size,
        height: widget.size,
        colorFilter: ColorFilter.mode(context.colors.ink, BlendMode.srcIn),
        semanticsLabel: 'Repwise',
      ),
    );
  }
}
