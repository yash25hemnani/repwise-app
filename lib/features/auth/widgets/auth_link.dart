import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';

// Text link on the login and signup pages, with an optional question before it
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.onTap,
    this.question,
  });

  final String label;
  final VoidCallback onTap;
  final String? question;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final link = TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.symmetric(horizontal: question == null ? 16 : 8),
        textStyle: AppTheme.tileText(
          14,
          color: c.ink,
          weight: FontWeight.w700,
        ),
      ),
      child: Text(label),
    );

    if (question == null) return link;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Matches the link's end padding, so the pair sits centred
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            question!,
            style: AppTheme.tileText(14, color: c.textSecondary),
          ),
        ),
        link,
      ],
    );
  }
}
