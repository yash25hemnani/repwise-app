import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/features/auth/widgets/auth_logo.dart';

// Centred logo with the page title and a line of text under it
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.logoSize = 176,
    this.showLogo = true,
    this.loading = false,
  });

  final String title;
  final String subtitle;
  final double logoSize;

  // Off while the keyboard is open, to leave room for the form
  final bool showLogo;

  // Turns the logo
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final logo = showLogo
        ? Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: AuthLogo(size: logoSize, turning: loading),
          )
        : const SizedBox.shrink();

    return Column(
      children: [
        if (MediaQuery.disableAnimationsOf(context))
          logo
        else
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: logo,
          ),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTheme.tileText(
            28,
            color: c.ink,
            weight: FontWeight.w600,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTheme.tileText(15, color: c.textSecondary),
        ),
      ],
    );
  }
}
