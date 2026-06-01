import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/audience_notifier.dart';

class AudienceStatusBanner extends ConsumerWidget {
  const AudienceStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audState = ref.watch(audienceProvider);

    if (!audState.isJoined) {
      return const SizedBox.shrink();
    }

    final isWatching = audState.remoteUid != null;
    final text = isWatching ? AppStrings.watching : AppStrings.waitingForHost;
    final color = isWatching ? AppColors.success.withOpacity(0.2) : Colors.orangeAccent.withOpacity(0.2);
    final icon = isWatching ? Icons.remove_red_eye_rounded : Icons.hourglass_empty_rounded;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 1.5,
                shadows: [
                  Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
