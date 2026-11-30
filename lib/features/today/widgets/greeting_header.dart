import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/theme/app_theme.dart';
import 'package:repwise/features/auth/providers/auth_provider.dart';
import 'package:repwise/features/profile/providers/user_provider.dart';
import 'package:repwise/features/today/widgets/notification_button.dart';

// "Hello, <first name>" with the bell on the right
class GreetingHeader extends ConsumerWidget {
  const GreetingHeader({super.key, required this.onNotifications});

  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider).value;
    final name = uid == null
        ? ''
        : ref.watch(userProfileProvider(uid)).value?.name.trim() ?? '';
    final firstName = name.split(RegExp(r'\s+')).first;

    return Row(
      children: [
        Expanded(
          child: Padding(
            // Lines the text up with what's inside the card below
            padding: const EdgeInsets.only(left: 14),
            child: Text(
              firstName.isEmpty ? 'Hello' : 'Hello, $firstName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.tileText(
                28,
                color: context.colors.ink,
                weight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        NotificationButton(onTap: onNotifications),
      ],
    );
  }
}
